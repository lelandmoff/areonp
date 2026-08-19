# Areon Architecture

Visual guide to how everything connects.

## System Overview

```
┌──────────────────────────────────────────────────────────────────┐
│                         USER'S COMPUTER                          │
├──────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌────────────────────────────────────────────────────────┐     │
│  │              AREON LAUNCHER (Tauri App)                │     │
│  ├────────────────────────────────────────────────────────┤     │
│  │                                                         │     │
│  │  ┌─────────────────────────────────────────────┐      │     │
│  │  │      React Frontend (Browser View)          │      │     │
│  │  ├─────────────────────────────────────────────┤      │     │
│  │  │                                              │      │     │
│  │  │  App.jsx           HomePage.jsx             │      │     │
│  │  │    ↓                    ↓                    │      │     │
│  │  │  services/api.js ←──────┘                   │      │     │
│  │  │    ↓                                         │      │     │
│  │  │  HTTP Requests (fetch)                      │      │     │
│  │  │                                              │      │     │
│  │  └──────────────────┬───────────────────────────      │     │
│  │                     │                                  │     │
│  │  ┌──────────────────▼──────────────────────────┐      │     │
│  │  │       Rust Backend (Native Code)            │      │     │
│  │  ├─────────────────────────────────────────────┤      │     │
│  │  │                                              │      │     │
│  │  │  main.rs:                                    │      │     │
│  │  │    • login() command                         │      │     │
│  │  │    • launch_game() command                   │      │     │
│  │  │    • setup_hosts_file()                      │      │     │
│  │  │    • check_and_clean_folder()                │      │     │
│  │  │                                              │      │     │
│  │  └──────────────────┬───────────────────────────      │     │
│  └─────────────────────┼──────────────────────────────────      │
│                        │                                         │
│                        │ HTTPS/HTTP                              │
│                        │                                         │
└────────────────────────┼─────────────────────────────────────────┘
                         │
                         │ Internet / Local Network
                         │
┌────────────────────────▼─────────────────────────────────────────┐
│                    BACKEND SERVER                                │
│               (Your PC or Remote Server)                         │
├──────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌────────────────────────────────────────────────────────┐     │
│  │         Flow Backend (Node.js + Express)              │     │
│  ├────────────────────────────────────────────────────────┤     │
│  │                                                         │     │
│  │  src/index.ts  ←── Main server entry                  │     │
│  │       ↓                                                │     │
│  │  ┌─────────────────────────────────────────┐          │     │
│  │  │     API Routes (src/api/)               │          │     │
│  │  ├─────────────────────────────────────────┤          │     │
│  │  │                                          │          │     │
│  │  │  launcher.ts (Launcher API)             │          │     │
│  │  │  ├── POST   /fusion/launcher/login      │          │     │
│  │  │  ├── GET    /fusion/launcher/profile    │          │     │
│  │  │  ├── GET    /fusion/launcher/locker     │          │     │
│  │  │  ├── POST   /fusion/launcher/equip      │          │     │
│  │  │  ├── GET    /fusion/launcher/shop       │          │     │
│  │  │  ├── POST   /fusion/launcher/purchase   │          │     │
│  │  │  ├── GET    /fusion/launcher/friends    │          │     │
│  │  │  └── ...more endpoints                  │          │     │
│  │  │                                          │          │     │
│  │  └──────────────────┬───────────────────────          │     │
│  │                     │                                  │     │
│  │  ┌──────────────────▼──────────────────────┐          │     │
│  │  │   Game Routes (src/routes/)             │          │     │
│  │  ├─────────────────────────────────────────┤          │     │
│  │  │                                          │          │     │
│  │  │  auth.ts         ← OAuth tokens         │          │     │
│  │  │  mcp.ts          ← Profile management   │          │     │
│  │  │  storefront.ts   ← Item shop            │          │     │
│  │  │  friends.ts      ← Friend system        │          │     │
│  │  │  matchmaking.ts  ← Game servers         │          │     │
│  │  │  timeline.ts     ← Events               │          │     │
│  │  │  ...                                     │          │     │
│  │  │                                          │          │     │
│  │  └──────────────────┬───────────────────────          │     │
│  └─────────────────────┼──────────────────────────────────      │
│                        │                                         │
│  ┌─────────────────────▼──────────────────────────────────┐     │
│  │                   MongoDB Database                      │     │
│  ├─────────────────────────────────────────────────────────┤     │
│  │                                                          │     │
│  │  Collections:                                           │     │
│  │  ├── users        ← Account data                        │     │
│  │  ├── profiles     ← Player profiles & items             │     │
│  │  ├── friends      ← Friend lists                        │     │
│  │  └── mmcodes      ← Matchmaking codes                   │     │
│  │                                                          │     │
│  └──────────────────────────────────────────────────────────     │
│                                                                   │
│  ┌──────────────────────────────────────────────────────────     │
│  │               Discord Bot (Optional)                     │     │
│  ├──────────────────────────────────────────────────────────     │
│  │                                                           │     │
│  │  • OAuth authentication                                  │     │
│  │  • Role management                                       │     │
│  │  • Server announcements                                  │     │
│  │  • Cross-ban system                                      │     │
│  │                                                           │     │
│  └──────────────────────────────────────────────────────────     │
│                                                                   │
└───────────────────────────────────────────────────────────────────┘
```

## Data Flow Examples

### 1. Login Flow

```
User enters credentials in launcher
         │
         ▼
┌────────────────────┐
│   App.jsx          │
│   handleLogin()    │
└─────────┬──────────┘
          │
          ▼
┌────────────────────┐
│   Rust main.rs     │
│   login() command  │
└─────────┬──────────┘
          │
          │ POST /fusion/launcher/login
          │ { email, password }
          ▼
┌────────────────────────────────┐
│   Backend launcher.ts          │
│   1. Validate credentials      │
│   2. Generate JWT token        │
│   3. Query MongoDB for user    │
└─────────┬──────────────────────┘
          │
          │ Response:
          │ { accessToken, accountId, displayName, ... }
          ▼
┌────────────────────┐
│   App.jsx          │
│   setSession()     │
└────────────────────┘
```

### 2. Shop Purchase Flow

```
User clicks "Buy" on item
         │
         ▼
┌────────────────────┐
│   ShopPage.jsx     │
│   handlePurchase() │
└─────────┬──────────┘
          │
          ▼
┌────────────────────┐
│   api.js           │
│   purchaseItem()   │
└─────────┬──────────┘
          │
          │ POST /fusion/launcher/purchase
          │ Authorization: Bearer eg1~...
          │ { offerId }
          ▼
┌────────────────────────────────────┐
│   Backend launcher.ts              │
│   1. Verify token                  │
│   2. Check V-Bucks balance         │
│   3. Add items to profile          │
│   4. Deduct V-Bucks                │
│   5. Save to MongoDB               │
└─────────┬──────────────────────────┘
          │
          │ Response:
          │ { success, spent, vbucks, granted }
          ▼
┌────────────────────┐
│   ShopPage.jsx     │
│   Update UI        │
│   Show notification│
└────────────────────┘
```

### 3. Locker Equip Flow

```
User clicks "Equip" on skin
         │
         ▼
┌────────────────────┐
│   LockerPage.jsx   │
│   handleEquip()    │
└─────────┬──────────┘
          │
          ▼
┌────────────────────┐
│   api.js           │
│   equipItem()      │
└─────────┬──────────┘
          │
          │ POST /fusion/launcher/equip
          │ Authorization: Bearer eg1~...
          │ { slot: "character", templateId: "..." }
          ▼
┌────────────────────────────────────┐
│   Backend launcher.ts              │
│   1. Verify token                  │
│   2. Check user owns item          │
│   3. Update equipped slot          │
│   4. Increment profile revision    │
│   5. Save to MongoDB               │
└─────────┬──────────────────────────┘
          │
          │ Response:
          │ { success, slot, item }
          ▼
┌────────────────────┐
│   LockerPage.jsx   │
│   Update equipped  │
│   Show checkmark   │
└────────────────────┘
```

### 4. Game Launch Flow

```
User clicks "Launch Game"
         │
         ▼
┌────────────────────┐
│   App.jsx          │
│   handleLaunch()   │
└─────────┬──────────┘
          │
          ▼
┌────────────────────────────────┐
│   Rust main.rs                 │
│   1. setup_hosts_file()        │
│   2. patch_game_folder()       │
│   3. launch_game()             │
│   4. Wait for FortniteClient   │
│   5. Inject Erbium DLL         │
└─────────┬──────────────────────┘
          │
          │ Game starts and connects to:
          │ ✓ Backend (auth & profiles)
          │ ✓ Matchmaker (game servers)
          │ ✓ XMPP (chat/friends)
          ▼
┌────────────────────────────────┐
│   Fortnite Client Running      │
│   ✓ Authenticated              │
│   ✓ Profile loaded             │
│   ✓ Erbium mod injected        │
└────────────────────────────────┘
```

## API Request Flow

### Authenticated Request Pattern

```
Frontend Component
    ↓ calls
api.getProfile(accessToken)
    ↓ sends
┌───────────────────────────────────┐
│ GET /fusion/launcher/profile      │
│ Authorization: Bearer eg1~token   │
└─────────────┬─────────────────────┘
              │
              ▼
Backend middleware: launcherAuth()
    ├─ 1. Extract token from header
    ├─ 2. Decode JWT
    ├─ 3. Check token in global.accessTokens
    ├─ 4. Verify not expired
    ├─ 5. Load user from MongoDB
    └─ 6. Attach user to req.user
              │
              ▼ (if valid)
Route handler: /fusion/launcher/profile
    ├─ 1. Get profile from MongoDB
    ├─ 2. Extract athena data
    ├─ 3. Format response
    └─ 4. Send JSON
              │
              ▼
Frontend receives response
    ├─ Handle success: setProfile(data)
    └─ Handle error: showNotification()
```

## Token Lifecycle

```
1. Login
   User credentials → Backend
                     ↓
              Generate JWT:
              {
                sub: accountId,
                dn: displayName,
                creation_date: now,
                hours_expire: 8
              }
                     ↓
              Sign with JWT_SECRET
                     ↓
              Format: eg1~<base64_jwt>
                     ↓
              Store in global.accessTokens
                     ↓
              Return to launcher

2. Usage (Next 8 hours)
   Every API call includes:
   Authorization: Bearer eg1~...
                     ↓
   Backend validates:
   • Token exists in global.accessTokens
   • Token not expired
   • User not banned
                     ↓
   Request processed

3. Expiration (After 8 hours)
   Token expires
                     ↓
   API calls fail with 401
                     ↓
   Launcher shows "Session expired"
                     ↓
   User logs in again

4. Logout
   User clicks "Logout"
                     ↓
   POST /fusion/launcher/logout
                     ↓
   Backend removes token from global.accessTokens
                     ↓
   Token invalidated immediately
```

## File Structure Deep Dive

### Launcher Structure
```
AreonLauncher/
├── src/                          # React Frontend
│   ├── services/
│   │   ├── api.js               # 🔥 API client
│   │   └── README.md            # API docs
│   ├── App.jsx                  # Main app
│   ├── HomePage.jsx             # Home page
│   ├── NotificationModal.jsx    # Notifications
│   ├── styles.css               # Styles
│   └── assets/                  # Images
│
├── src-tauri/                   # Rust Backend
│   ├── src/
│   │   └── main.rs             # 🔥 Tauri commands
│   ├── Cargo.toml              # Rust deps
│   └── tauri.conf.json         # Tauri config
│
├── package.json                # Node deps
└── vite.config.js              # Vite config
```

### Backend Structure
```
flow backend main/
├── src/
│   ├── api/                    # Launcher API
│   │   ├── launcher.ts        # 🔥 Main API
│   │   ├── codes.ts
│   │   ├── profile.ts
│   │   └── user.ts
│   │
│   ├── routes/                # Game API
│   │   ├── auth.ts           # OAuth
│   │   ├── mcp.ts            # Profiles
│   │   ├── storefront.ts     # Shop
│   │   ├── friends.ts
│   │   ├── matchmaking.ts
│   │   └── ...
│   │
│   ├── model/                 # MongoDB models
│   │   ├── user.js
│   │   ├── profiles.js
│   │   └── friends.js
│   │
│   ├── utilities/             # Helper functions
│   ├── tokenManager/          # JWT handling
│   ├── xmpp/                  # XMPP server
│   ├── bot/                   # Discord bot
│   └── index.ts              # 🔥 Server entry
│
├── Config/                    # Config files
│   ├── launcher_news.json
│   └── launcher_motd.json
│
├── .env                      # 🔥 Configuration
├── package.json              # Node deps
└── tsconfig.json             # TypeScript config
```

## Port Configuration

```
Component              Port    Protocol   Purpose
─────────────────────────────────────────────────────────
Backend Server         3551    HTTP/HTTPS Main API
MongoDB               27017    TCP        Database
XMPP Server           80      TCP/WS     Chat/Friends
Matchmaker           varies   TCP/UDP    Game servers
Discord Bot          N/A      WebSocket  Discord API
ngrok Tunnel         varies   HTTPS      External access
```

## Environment Variables

### Backend (.env)
```env
# Core
MONGO_URI=mongodb://127.0.0.1/momentum
PORT=3551
NAME=Areon Backend
JWT_SECRET=<auto-generated>

# Discord
BOT_TOKEN=<your_bot_token>
GUILD_ID=<your_guild_id>

# Game
MAIN_SEASON=12
GAME_SERVERS=127.0.0.1:8080:playlist_defaultsolo
MATCHMAKER_IP=wss://oldmm.nexusfn.net

# Features
ENABLE_CROSS_BANS=false
ENABLE_CLOUD=false
ALLOW_REBOOT=true

# Storage
USE_S3=false
USE_REDIS=false

# Debug
DEBUG_LOG=false
```

### Launcher (main.rs)
```rust
const BACKEND_URL: &str = "https://your-backend-url";
const DISCORD_INVITE: &str = "https://discord.gg/your-invite";
```

### API Service (api.js)
```javascript
const BASE_URL = 'https://your-backend-url';
```

## Security Layers

```
┌─────────────────────────────────────┐
│  1. Transport Security (HTTPS)      │
│     • TLS encryption                │
│     • Certificate validation        │
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│  2. Authentication (JWT)            │
│     • Token validation              │
│     • Expiration check              │
│     • Signature verification        │
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│  3. Authorization (Middleware)      │
│     • User lookup                   │
│     • Ban check                     │
│     • Permission check              │
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│  4. Input Validation                │
│     • Type checking                 │
│     • Sanitization                  │
│     • Rate limiting                 │
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│  5. Database Security               │
│     • Query validation              │
│     • Password hashing (bcrypt)     │
│     • Data isolation                │
└─────────────────────────────────────┘
```

## Scalability Considerations

### Current Architecture (Single Server)
```
All components on one machine:
├── MongoDB (local)
├── Backend Server (Node.js)
├── Discord Bot
└── XMPP Server

Good for: 1-50 players
```

### Scalable Architecture (Future)
```
┌─────────────────────────────────────┐
│        Load Balancer (nginx)        │
└─────────────────┬───────────────────┘
                  │
        ┌─────────┼─────────┐
        │         │         │
┌───────▼──┐ ┌────▼────┐ ┌─▼────────┐
│Backend 1 │ │Backend 2│ │Backend 3 │
└────┬─────┘ └────┬────┘ └─────┬────┘
     │            │            │
     └────────────┼────────────┘
                  │
     ┌────────────▼────────────┐
     │  Redis (Session Store)  │
     └────────────┬────────────┘
                  │
     ┌────────────▼────────────┐
     │  MongoDB (Replica Set)  │
     └─────────────────────────┘

Good for: 100+ players
```

## Monitoring Points

```
1. Backend Health
   ├── GET /  (status check)
   ├── CPU usage
   ├── Memory usage
   └── Response times

2. Database Health
   ├── Connection status
   ├── Query performance
   ├── Collection sizes
   └── Index efficiency

3. Launcher Metrics
   ├── Active sessions (heartbeat)
   ├── Login success rate
   ├── Error frequency
   └── Feature usage

4. Game Server Health
   ├── Player count
   ├── Server uptime
   ├── Matchmaking queue
   └── Connection quality
```

---

This architecture provides a solid foundation for a Fortnite private server with room to scale as your player base grows.
