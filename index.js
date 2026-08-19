const express = require("express");
const app = express();
const mongoose = require("mongoose");
const fs = require("fs");
const path = require("path");
const rateLimit = require("express-rate-limit");
const compression = require("compression");
const jwt = require("jsonwebtoken");
const config = JSON.parse(fs.readFileSync("./Config/config.json").toString());

const log = require("./structs/log.js");
const error = require("./structs/error.js");
const functions = require("./structs/functions.js");
const Profile = require("./model/profiles.js");
const profileManager = require("./structs/profile.js");

function formatRuntimeError(err) {
    if (!err) return "Unknown error";
    if (err.stack) return err.stack;
    if (err.message) return err.message;
    return String(err);
}

process.on("unhandledRejection", err => {
    log.error(`Unhandled promise rejection: ${formatRuntimeError(err)}`);
});

process.on("uncaughtException", err => {
    log.error(`Uncaught exception: ${formatRuntimeError(err)}`);
});

function installExpressAsyncErrorBridge() {
    const Layer = require("express/lib/router/layer");
    if (Layer.prototype.__ProjectAreonAsyncErrorBridge) return;

    Layer.prototype.handle_request = function handleRequest(req, res, next) {
        const fn = this.handle;

        if (fn.length > 3) return next();

        try {
            const result = fn(req, res, next);
            if (result && typeof result.catch == "function") result.catch(next);
        } catch (err) {
            next(err);
        }
    };

    Layer.prototype.__ProjectAreonAsyncErrorBridge = true;
}

installExpressAsyncErrorBridge();

if (!fs.existsSync("./ClientSettings")) fs.mkdirSync("./ClientSettings");

global.JWT_SECRET = functions.MakeID();
const PORT = Number(process.env.PORT || config.server?.port) || 3551;
const REDIRECT_PORT = Number(process.env.REDIRECT_PORT || config.server?.redirectPort) || 8080;
// Bind to all IPv4 interfaces so Radmin VPN peers (26.x.x.x) can connect.
// Node's default "::" can fall through to IPv6 only on Windows and miss Radmin's
// IPv4 address. Forcing 0.0.0.0 is unambiguous.
const BIND_HOST = process.env.BIND_HOST || "0.0.0.0";

mongoose.set("strictQuery", true);

const tokens = JSON.parse(fs.readFileSync("./tokenManager/tokens.json").toString());

for (const tokenType of ["accessTokens", "refreshTokens", "clientTokens"]) {
    if (!Array.isArray(tokens[tokenType])) tokens[tokenType] = [];

    tokens[tokenType] = tokens[tokenType].filter(tokenEntry => {
        try {
            if (!tokenEntry || typeof tokenEntry.token !== "string") return false;

            const decodedToken = jwt.decode(tokenEntry.token.replace("eg1~", ""));
            if (!decodedToken || !decodedToken.creation_date || !Number.isFinite(Number(decodedToken.hours_expire))) {
                return false;
            }

            return DateAddHours(new Date(decodedToken.creation_date), Number(decodedToken.hours_expire)).getTime() > new Date().getTime();
        } catch {
            return false;
        }
    });
}

fs.writeFileSync("./tokenManager/tokens.json", JSON.stringify(tokens, null, 2));

global.accessTokens = tokens.accessTokens;
global.refreshTokens = tokens.refreshTokens;
global.clientTokens = tokens.clientTokens;

global.exchangeCodes = [];

mongoose.connect(config.mongodb.database, (err) => {
    if (err) {
        log.error(`MongoDB initial connection failed: ${err.message}`);
        return;
    }

    log.backend("App successfully connected to MongoDB!");
    removeLegacyBrandingFromStoredProfiles();
});

mongoose.connection.on("error", err => {
    log.error(`MongoDB connection error: ${err && err.message ? err.message : err}`);
});

async function removeLegacyBrandingFromStoredProfiles() {
    try {
        const storedProfiles = await Profile.find({});
        let updated = 0;

        for (const storedProfile of storedProfiles) {
            const before = JSON.stringify(storedProfile.profiles);
            profileManager.removeLegacyBranding(storedProfile.profiles);

            if (JSON.stringify(storedProfile.profiles) == before) continue;

            storedProfile.markModified("profiles");
            await storedProfile.save();
            updated++;
        }

        if (updated > 0) {
            log.backend(`Removed legacy backend branding from ${updated} stored profile(s).`);
        }
    } catch (err) {
        log.error(`Failed to remove legacy backend branding: ${err.message}`);
    }
}

app.use(rateLimit({
    windowMs: 0.5 * 60 * 1000,
    max: 1000,
    standardHeaders: true,
    legacyHeaders: false,
    keyGenerator: (req) => req.ip || req.socket?.remoteAddress || "unknown"
}));
// Full-profile MCP responses (and other large JSON payloads) went over the
// wire uncompressed. gzip is cheap relative to the JSON.stringify Express
// already does and meaningfully cuts response time for clients on the arena
// solo/BR profile size responses this server actually sends.
app.use(compression());
app.use((req, res, next) => {
    res.header("Access-Control-Allow-Origin", "*");
    res.header("Access-Control-Allow-Headers", "Origin, X-Requested-With, Content-Type, Accept, Authorization");
    res.header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS");

    if (req.method === "OPTIONS") return res.sendStatus(204);

    next();
});

app.use((req, res, next) => {
    const started = Date.now();
    const route = req.originalUrl.toLowerCase();
    const shouldLog = [
        "/account/api/oauth",
        "/epic/oauth",
        "/party/api",
        "/fortnite/api/game/v2/matchmaking",
        "/fortnite/api/matchmaking",
        "/api/v2/discovery",
        "/api/v1/discovery",
        "/links/api/fn",
        // All of cloudstorage, not just DefaultEngine.ini. Matching only that one
        // filename made every other hotfix file invisible, which is how the claim
        // "this build only ever requests DefaultEngine.ini" survived unchallenged.
        "/fortnite/api/cloudstorage",
        // Content and events. Their absence from this list cost real debugging
        // time: a request that is not logged looks exactly like a request that
        // was never made, and both /api/content/v2/launch-data and the events
        // endpoint were wrongly written off as "the client never asks for it"
        // when in fact they were being served the whole time.
        "/api/content",
        "/content/api/pages",
        "/content-controls",
        "/hotconfigs",
        "/api/v1/events",
        "/api/launcher"
    ].some(prefix => route.startsWith(prefix));

    if (!shouldLog) return next();

    res.on("finish", () => {
        log.backend(`${req.method} ${req.originalUrl} -> ${res.statusCode} (${Date.now() - started}ms)`);
    });

    next();
});
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use("/assets", express.static(path.join(__dirname, "responses", "assets"), {
    etag: true,
    setHeaders(res) {
        res.setHeader("Cache-Control", "no-cache");
    }
}));

fs.readdirSync("./routes").forEach(fileName => {
    app.use(require(`./routes/${fileName}`));
});

function getRadminAddresses() {
    try {
        const os = require("os");
        const addrs = [];
        for (const iface of Object.values(os.networkInterfaces())) {
            for (const info of iface || []) {
                if (info.family === "IPv4" && !info.internal) addrs.push(info.address);
            }
        }
        return addrs;
    } catch {
        return [];
    }
}

function startApiListener(port, label, required = true) {
    return app.listen(port, BIND_HOST, () => {
        log.backend(`${label} listening on ${BIND_HOST}:${port}`);
        if (BIND_HOST === "0.0.0.0") {
            const radmin = getRadminAddresses().filter(a => a.startsWith("26."));
            const lan = getRadminAddresses().filter(a => !a.startsWith("26."));
            if (radmin.length) log.backend(`  Radmin clients should point BACKEND_URL at: ${radmin.map(a => `http://${a}:${port}`).join(", ")}`);
            if (lan.length) log.backend(`  LAN clients can use: ${lan.map(a => `http://${a}:${port}`).join(", ")}`);
        }
    }).on("error", async (err) => {
        if (err.code == "EADDRINUSE") {
            const envName = label == "App" ? "PORT" : "REDIRECT_PORT";
            log.error(`${label} port ${port} is already in use. Stop the old backend or set ${envName} to another port.`);
            if (required) {
                await functions.sleep(3000);
                process.exit(1);
            }
            return;
        }

        log.error(`${label} failed to listen on port ${port}: ${err.message}`);
        if (required) {
            await functions.sleep(3000);
            process.exit(1);
        }
    });
}

startApiListener(PORT, "App");

if (REDIRECT_PORT && REDIRECT_PORT != PORT) {
    startApiListener(REDIRECT_PORT, "Redirect API", false);
}

require("./xmpp/xmpp.js");
require("./matchmaker/gameServerSupervisor.js").startOnBoot();
try {
    require("./DiscordBot");
} catch (e) {
    if (e.code !== "MODULE_NOT_FOUND") log.error(`Discord bot failed to start: ${formatRuntimeError(e)}`);
}

function isClientDisconnect(err, req) {
    if (!err) return false;
    // raw-body (used by express.json/urlencoded) tags aborted uploads like this.
    if (err.type === "request.aborted") return true;
    if (err.message === "request aborted") return true;
    if (["ECONNABORTED", "ECONNRESET", "EPIPE"].includes(err.code)) return true;
    // Socket was torn down before the body finished arriving.
    if (req && (req.aborted || (req.socket && req.socket.destroyed))) return true;
    return false;
}

app.use((err, req, res, next) => {
    // Clients (the Fortnite launcher in particular) frequently abort token
    // requests mid-flight during login retries. The body is already gone and
    // the socket is dead, so there's nothing to log loudly or respond to.
    if (isClientDisconnect(err, req)) {
        log.backend(`${req.method} ${req.originalUrl} aborted by client (no response sent)`);
        return;
    }

    // Enhanced error logging: capture full error details including stack trace
    const errorDetails = formatRuntimeError(err);
    const requestInfo = `${req.method} ${req.originalUrl}`;
    const userAgent = req.headers["user-agent"] || "unknown";
    const accountId = req.user?.accountId || "unauthenticated";
    
    log.error(`${requestInfo} failed for ${accountId}: ${errorDetails}`);
    log.error(`User-Agent: ${userAgent}`);
    
    // Log request body for MCP operations to help diagnose validation failures
    if (req.originalUrl.includes("/profile/") && req.body && Object.keys(req.body).length > 0) {
        log.error(`Request body: ${JSON.stringify(req.body).substring(0, 500)}`);
    }

    if (res.headersSent) return next(err);

    return error.createError(
        "errors.com.epicgames.common.server_error",
        "The backend hit an internal error while processing this request.",
        [], 1000, "server_error", 500, res
    );
});

// if endpoint not found, return this error
app.use((req, res, next) => {
    error.createError(
        "errors.com.epicgames.common.not_found",
        "Sorry the resource you were trying to find could not be found",
        undefined, 1004, undefined, 404, res
    );
});

function DateAddHours(pdate, number) {
    let date = pdate;
    date.setHours(date.getHours() + number);

    return date;
}