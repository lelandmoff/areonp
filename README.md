# Areon - Fortnite Backend + Launcher

A complete Fortnite private server solution with a custom launcher built with Tauri and React.

## 🎮 What's Included

- **Flow Backend** - Fortnite backend server (Express/TypeScript)
- **Areon Launcher** - Desktop launcher (Tauri + React)
- **API Service** - Centralized API client for launcher
- **Complete Documentation** - Setup guides and API reference

## 📁 Project Structure

```
Areon/
├── Areon-Launcher-Tauri/AreonLauncher/     # Tauri launcher
│   ├── src/                                 # React frontend
│   │   ├── services/api.js                 # 🆕 API service
│   │   ├── App.jsx                         # Main app
│   │   └── HomePage.jsx                    # Home page
│   └── src-tauri/                          # Rust backend
│       └── src/main.rs                     # ✅ Updated for new API
│
└── Old Areon/Areonpt2 Launcher/
    └── flow backend main/                  # Backend server
        ├── src/
        │   ├── api/launcher.ts             # 🔥 Flow Launcher API
        │   ├── routes/                     # Game endpoints
        │   └── index.ts                    # Server entry
        ├── .env                            # Configuration
        └── package.json
```

## 🚀 Quick Start

### 1. Start Backend
```bash
cd "Old Areon\Areonpt2 Launcher\flow backend main"
npm install
npm start
```

### 2. Start Launcher
```bash
cd "Areon-Launcher-Tauri\AreonLauncher"
npm install
npm run tauri dev
```

### 3. Create Account & Login
See `QUICK_SETUP.md` for detailed instructions.

## 📚 Documentation

| File | Description |
|------|-------------|
| **QUICK_SETUP.md** | 5-minute setup guide - start here! |
| **BACKEND_CONNECTION.md** | Complete API documentation & architecture |
| **INTEGRATION_EXAMPLE.md** | Code examples & refactoring guide |
| **src/services/README.md** | API service usage & examples |

## 🔌 Connection Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      Areon Launcher (Tauri)                  │
├─────────────────────────────────────────────────────────────┤
│  React Frontend (src/)                                       │
│  ├── App.jsx                 ──┐                            │
│  ├── HomePage.jsx             │  Uses                       │
│  └── services/api.js ◄────────┘                            │
│      │                                                       │
│      │ Exports: login, getProfile, getShop, etc.           │
│      │                                                       │
├─────────────────────────────────────────────────────────────┤
│  Rust Backend (src-tauri/src/)                              │
│  └── main.rs                                                │
│      └── login() command  ──┐                               │
└──────────────────────────────┼──────────────────────────────┘
                               │
                               │ HTTP/HTTPS
                               │
┌──────────────────────────────▼──────────────────────────────┐
│              Flow Backend (Express/TypeScript)               │
├─────────────────────────────────────────────────────────────┤
│  API Routes (src/api/launcher.ts)                           │
│  ├── POST   /fusion/launcher/login                          │
│  ├── GET    /fusion/launcher/profile                        │
│  ├── GET    /fusion/launcher/locker                         │
│  ├── POST   /fusion/launcher/equip                          │
│  ├── GET    /fusion/launcher/shop                           │
│  ├── POST   /fusion/launcher/purchase                       │
│  ├── GET    /fusion/launcher/friends                        │
│  ├── GET    /fusion/launcher/news                           │
│  └── ...and more                                            │
│                                                              │
│  Game Routes (src/routes/)                                  │
│  ├── auth.ts         - OAuth token generation               │
│  ├── mcp.ts          - Profile management                   │
│  ├── storefront.ts   - Item shop                            │
│  └── ...                                                     │
├─────────────────────────────────────────────────────────────┤
│                        MongoDB                               │
│  ├── Users           - Account data                         │
│  ├── Profiles        - Player profiles                      │
│  └── Friends         - Friend lists                         │
└─────────────────────────────────────────────────────────────┘
```

## 🔥 What's New

### ✅ Centralized API Service
```javascript
// Before: Scattered fetch calls
const res = await fetch('https://backend.com/api/news', { headers: {...} });

// After: Clean API service
import api from './services/api';
const { news } = await api.getNews();
```

### ✅ Updated Rust Backend
The Tauri login command now uses the new `/fusion/launcher/login` endpoint:

```rust
// src-tauri/src/main.rs - Line 26
#[tauri::command]
async fn login(email: String, password: String) -> Result<Session, String> {
    // Now uses /fusion/launcher/login instead of /account/api/oauth/token
    let res = client
        .post(format!("{BACKEND_URL}/fusion/launcher/login"))
        .json(&serde_json::json!({ "email": email, "password": password }))
        .send()
        .await?;
    // ...
}
```

### ✅ Complete Documentation
- Full API reference with examples
- Error handling guides
- Testing instructions
- Production deployment tips

## 🎯 Key Features

### Launcher
- ✅ Login with email/password
- ✅ Discord OAuth integration
- ✅ News feed
- ✅ Item shop
- ✅ Locker management
- ✅ V-Bucks tracking
- ✅ Game launcher
- ✅ Auto-updates
- ✅ Real-time polling

### Backend
- ✅ Account system
- ✅ Profile management
- ✅ Item shop rotation
- ✅ Locker system
- ✅ Friends list
- ✅ V-Bucks economy
- ✅ Matchmaking codes
- ✅ Discord bot integration
- ✅ XMPP messaging
- ✅ Game server management

## 🔧 API Endpoints

### Authentication
- `POST /fusion/launcher/register` - Create account
- `POST /fusion/launcher/login` - Login
- `POST /fusion/launcher/logout` - Logout
- `POST /fusion/launcher/password` - Change password

### Profile
- `GET /fusion/launcher/profile` - Full profile
- `GET /fusion/launcher/vbucks` - V-Bucks balance
- `GET /fusion/launcher/state` - Launcher state
- `GET /fusion/launcher/news` - News & MOTD

### Locker
- `GET /fusion/launcher/locker` - Get items
- `POST /fusion/launcher/equip` - Equip item

### Shop
- `GET /fusion/launcher/shop` - Current shop
- `POST /fusion/launcher/purchase` - Buy item

### Social
- `GET /fusion/launcher/friends` - Friends list
- `GET /fusion/launcher/lookup/:name` - Find user

### Server
- `GET /fusion/launcher/status` - Server status
- `GET /fusion/launcher/servers` - Game servers
- `GET /fusion/launcher/players` - Player count

[See BACKEND_CONNECTION.md for complete API reference]

## 💻 Usage Examples

### Login
```javascript
import api from './services/api';

const session = await api.login('user@example.com', 'password123');
console.log('Logged in as:', session.displayName);
```

### Get Profile
```javascript
const profile = await api.getProfile(session.accessToken);
console.log('V-Bucks:', profile.vbucks);
console.log('Level:', profile.level);
```

### Browse Shop
```javascript
const { featured, daily } = await api.getShop();
console.log('Featured items:', featured.length);
```

### Purchase Item
```javascript
const result = await api.purchaseItem(session.accessToken, offerId);
console.log('Purchased:', result.granted[0].name);
```

### Equip Skin
```javascript
await api.equipItem(
  session.accessToken, 
  'character', 
  'AthenaCharacter:cid_001_athena_commando_f_default'
);
```

[See src/services/README.md for more examples]

## 🔐 Authentication

The launcher uses JWT tokens in Epic Games format:

```
eg1~<base64_encoded_jwt>
```

Include in requests as:
```
Authorization: Bearer eg1~...
```

Tokens expire after 8 hours. Login again to refresh.

## 🌐 Deployment

### Local (Development)
```bash
# Backend runs on http://localhost:3551
# Launcher connects to localhost
```

### ngrok (Testing)
```bash
ngrok http 3551
# Update BACKEND_URL to https://abc123.ngrok-free.dev
```

### Production
- Deploy backend to VPS/cloud
- Setup reverse proxy (nginx)
- Get SSL certificate
- Update launcher BACKEND_URL

[See QUICK_SETUP.md for deployment guide]

## 🛠️ Configuration

### Backend (.env)
```env
MONGO_URI="mongodb://127.0.0.1/momentum"
BOT_TOKEN="your_discord_bot_token"
GUILD_ID="your_discord_guild_id"
PORT=3551
MAIN_SEASON=12
```

### Launcher (main.rs)
```rust
const BACKEND_URL: &str = "https://your-backend-url-here";
```

### API Service (api.js)
```javascript
const BASE_URL = 'https://your-backend-url-here';
```

## 📊 Database Schema

### Users Collection
```javascript
{
  accountId: "uuid",
  username: "string",
  username_lower: "string",
  email: "string",
  password: "bcrypt_hash",
  discordId: "string",
  created: "ISODate",
  banned: false
}
```

### Profiles Collection
```javascript
{
  accountId: "uuid",
  profiles: {
    athena: {
      items: { /* locker items */ },
      stats: { level, season_num, ... },
      rvn: 1
    },
    common_core: {
      items: { "Currency:MtxPurchased": { quantity: 1000 } }
    }
  }
}
```

## 🔍 Testing

### Test Backend
```bash
curl http://localhost:3551
# Should return: {"status":"ok","version":"1.8.1",...}
```

### Test Login
```bash
curl -X POST http://localhost:3551/fusion/launcher/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"test123"}'
```

### Test Shop
```bash
curl http://localhost:3551/fusion/launcher/shop
```

## 📝 Development

### Making Changes

**Backend:**
```bash
# Edit src/api/launcher.ts
npm run build
npm start
```

**Launcher Frontend:**
```bash
# Edit src/App.jsx
# Hot reload works automatically
```

**Launcher Rust:**
```bash
# Edit src-tauri/src/main.rs
npm run tauri dev
# Recompiles automatically
```

## ❓ Common Issues

### Backend won't start
- Check MongoDB is running
- Verify port 3551 is available
- Check .env configuration

### Launcher can't connect
- Verify backend is running
- Check BACKEND_URL is correct
- Test with curl first

### Invalid credentials
- Check account exists in MongoDB
- Verify password hash
- Try creating new account

[See QUICK_SETUP.md for detailed troubleshooting]

## 🎓 Learning Resources

1. **Start Here**: `QUICK_SETUP.md` - Get running in 5 minutes
2. **API Reference**: `BACKEND_CONNECTION.md` - Complete endpoint docs
3. **Code Examples**: `INTEGRATION_EXAMPLE.md` - Usage patterns
4. **Service Docs**: `src/services/README.md` - API client guide

## 📦 Dependencies

### Backend
- Express - Web framework
- Mongoose - MongoDB ODM
- bcrypt - Password hashing
- jsonwebtoken - JWT tokens
- Socket.io - Real-time XMPP
- Discord.js - Discord bot

### Launcher
- Tauri - Desktop framework
- React - UI framework
- Vite - Build tool
- reqwest - HTTP client (Rust)

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Make changes
4. Test thoroughly
5. Submit pull request

## 📄 License

GPL-3.0 - See backend LICENSE file

## 🔗 Related

- **Backend**: Based on Momentum by Nexus-FN
- **Launcher**: Custom Tauri implementation
- **API**: Flow Launcher API specification

## 📞 Support

- Check documentation first
- Review error logs (backend + launcher console)
- Test endpoints with curl
- Verify environment configuration

---

**Everything is connected and ready to use!** 🚀

Start with `QUICK_SETUP.md` to get running, then explore the API documentation.
