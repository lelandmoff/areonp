# ✅ Connection Checklist

Use this checklist to verify everything is working correctly.

## Pre-Setup Checklist

- [ ] Node.js 18+ installed
- [ ] Rust and Cargo installed
- [ ] MongoDB installed and running
- [ ] Backend dependencies installed (`npm install`)
- [ ] Launcher dependencies installed (`npm install`)

## Configuration Checklist

### Backend Configuration
- [ ] `.env` file created from `.env.example`
- [ ] `MONGO_URI` configured
- [ ] `BOT_TOKEN` set (if using Discord)
- [ ] `GUILD_ID` set (if using Discord)
- [ ] `PORT` set (default: 3551)
- [ ] `MAIN_SEASON` set (default: 12)

### Launcher Configuration
- [ ] `BACKEND_URL` updated in `src-tauri/src/main.rs`
- [ ] `BASE_URL` updated in `src/services/api.js`
- [ ] Both URLs match your backend (localhost or ngrok)

## Backend Connection Checklist

### Backend Health
- [ ] Backend starts without errors
- [ ] MongoDB connection successful
- [ ] Backend status page loads: `http://localhost:3551`
- [ ] Returns JSON with `{"status":"ok",...}`

### Backend API Endpoints
Test with curl or browser:

- [ ] Status: `GET http://localhost:3551`
- [ ] News: `GET http://localhost:3551/fusion/launcher/news`
- [ ] Shop: `GET http://localhost:3551/fusion/launcher/shop`
- [ ] Version: `GET http://localhost:3551/fusion/launcher/version`

### ngrok (if used)
- [ ] ngrok installed
- [ ] Tunnel started: `ngrok http 3551`
- [ ] HTTPS URL obtained
- [ ] URL updated in launcher code

## Launcher Connection Checklist

### Build & Launch
- [ ] Launcher builds without errors
- [ ] No Rust compilation errors
- [ ] React dev server starts
- [ ] Tauri window opens

### UI Components
- [ ] Login screen displays
- [ ] Input fields work
- [ ] Buttons are clickable
- [ ] Images/assets load

### Console Checks (F12)
- [ ] No console errors on startup
- [ ] API service imported successfully
- [ ] No CORS errors
- [ ] No 404 errors

## Authentication Checklist

### Account Creation
- [ ] Can create account via backend API
- [ ] Account appears in MongoDB `users` collection
- [ ] Password is hashed (bcrypt)
- [ ] `accountId` is generated

### Login Flow
- [ ] Can enter email/password
- [ ] Login button triggers request
- [ ] Request goes to `/fusion/launcher/login`
- [ ] Returns `accessToken` and user data
- [ ] Session state updates
- [ ] Login screen disappears
- [ ] Home page appears

### Token Validation
- [ ] Access token starts with `eg1~`
- [ ] Token is valid JWT
- [ ] Can decode token payload
- [ ] Token includes `accountId` and `displayName`

## API Integration Checklist

### News & MOTD
- [ ] News section displays
- [ ] News items load from backend
- [ ] MOTD displays correctly
- [ ] Images load (if any)

### V-Bucks
- [ ] V-Bucks balance displays
- [ ] Balance updates when changed
- [ ] Polling works (refreshes every 5s)

### Item Shop
- [ ] Shop section displays
- [ ] Featured items load
- [ ] Daily items load
- [ ] Item images display
- [ ] Prices show correctly

### Profile
- [ ] Profile page displays
- [ ] Username shows
- [ ] Account ID shows
- [ ] Stats display (level, etc.)
- [ ] Discord info shows (if linked)

### Locker
- [ ] Locker page displays
- [ ] Items load from backend
- [ ] Can filter by type
- [ ] Equipped items highlighted
- [ ] Can equip/unequip items

### Friends (if implemented)
- [ ] Friends list displays
- [ ] Can search for users
- [ ] Can add friends
- [ ] Pending requests show

## Error Handling Checklist

### Network Errors
- [ ] Shows error if backend is offline
- [ ] Shows error for invalid credentials
- [ ] Shows error for expired tokens
- [ ] Error messages are user-friendly

### UI Feedback
- [ ] Loading states show during API calls
- [ ] Success notifications appear
- [ ] Error notifications appear
- [ ] Notifications auto-dismiss

## Advanced Features Checklist

### Discord Integration
- [ ] Discord link button works
- [ ] OAuth flow completes
- [ ] Discord ID saved to account
- [ ] Discord avatar displays
- [ ] Roles sync from Discord

### Game Launch
- [ ] Can select game folder
- [ ] Folder validation works
- [ ] HOSTS file setup works
- [ ] Game launches successfully
- [ ] Connects to backend

### Real-time Updates
- [ ] Heartbeat sends every 15s
- [ ] V-Bucks update in real-time
- [ ] Shop refreshes automatically
- [ ] Player count updates

### Auto-Updates
- [ ] Update check runs on startup
- [ ] Shows notification if update available
- [ ] Can download updates
- [ ] Update URL works

## Performance Checklist

### Backend Performance
- [ ] API responses under 200ms (local)
- [ ] No memory leaks
- [ ] No database connection issues
- [ ] Handles multiple concurrent requests

### Launcher Performance
- [ ] UI is responsive
- [ ] No lag when typing
- [ ] Images load quickly
- [ ] Smooth animations

### Network Performance
- [ ] API calls complete successfully
- [ ] No timeouts
- [ ] Retries work for failed requests
- [ ] Bandwidth usage is reasonable

## Security Checklist

### Authentication
- [ ] Passwords are never logged
- [ ] Tokens are stored securely
- [ ] HTTPS used (in production)
- [ ] Tokens expire after 8 hours

### Authorization
- [ ] Can only access own data
- [ ] Can't access other users' profiles
- [ ] Admin endpoints protected
- [ ] Token validation works

### Input Validation
- [ ] Email validation works
- [ ] Password strength enforced
- [ ] SQL injection prevented
- [ ] XSS prevented

## Documentation Checklist

### Files Exist
- [x] README.md
- [x] QUICK_SETUP.md
- [x] BACKEND_CONNECTION.md
- [x] INTEGRATION_EXAMPLE.md
- [x] ARCHITECTURE.md
- [x] CONNECTION_SUMMARY.md
- [x] CHECKLIST.md (this file)
- [x] src/services/README.md

### Documentation Quality
- [ ] All endpoints documented
- [ ] Examples provided
- [ ] Troubleshooting included
- [ ] Clear instructions

## Testing Checklist

### Unit Tests (if implemented)
- [ ] API service tests pass
- [ ] Rust command tests pass
- [ ] Backend route tests pass

### Integration Tests
- [ ] Login → Profile → Logout flow works
- [ ] Browse Shop → Purchase → Equip works
- [ ] Friend Add → Accept → Remove works

### End-to-End Tests
- [ ] Fresh install works
- [ ] Account creation → Login → Play works
- [ ] Update flow works
- [ ] Error recovery works

## Deployment Checklist (Optional)

### Production Backend
- [ ] Deployed to VPS/cloud
- [ ] Domain/subdomain configured
- [ ] SSL certificate installed
- [ ] Reverse proxy configured (nginx)
- [ ] Firewall rules set
- [ ] MongoDB secured
- [ ] Environment variables set
- [ ] Logs configured

### Production Launcher
- [ ] Built for release: `npm run tauri build`
- [ ] BACKEND_URL points to production
- [ ] Signed (code signing certificate)
- [ ] Tested on clean machine
- [ ] Auto-updater configured

## Maintenance Checklist

### Regular Checks
- [ ] Backend uptime monitored
- [ ] Database backups automated
- [ ] Error logs reviewed weekly
- [ ] Dependencies updated monthly
- [ ] Security patches applied

### User Feedback
- [ ] Bug reports tracked
- [ ] Feature requests logged
- [ ] Common issues documented
- [ ] FAQ updated

## Final Verification

Run through this complete flow:

1. **Start Backend**
   - [ ] Backend starts successfully
   - [ ] No console errors
   - [ ] MongoDB connected

2. **Start Launcher**
   - [ ] Launcher opens
   - [ ] No build errors
   - [ ] UI renders correctly

3. **Create Account**
   - [ ] Registration form works OR
   - [ ] Account created via API
   - [ ] Account in MongoDB

4. **Login**
   - [ ] Can enter credentials
   - [ ] Login succeeds
   - [ ] Home page loads

5. **Browse Content**
   - [ ] News loads
   - [ ] Shop loads
   - [ ] Profile loads

6. **Make Changes**
   - [ ] Can purchase items (if have V-Bucks)
   - [ ] Can equip items
   - [ ] Changes persist

7. **Logout**
   - [ ] Logout succeeds
   - [ ] Returns to login screen
   - [ ] Session cleared

8. **Login Again**
   - [ ] Can login with same credentials
   - [ ] Previous changes still there
   - [ ] Everything works

## Score Your Setup

Count your checkmarks:

- **90-100%**: 🎉 Perfect! Everything is working!
- **70-89%**: ✅ Good! Minor issues to fix
- **50-69%**: ⚠️ Partial. Need some work
- **Below 50%**: ❌ Review setup steps

## Common Issues Reference

| Issue | Solution | Documentation |
|-------|----------|---------------|
| Backend won't start | Check MongoDB, port in use | QUICK_SETUP.md |
| Can't connect | Verify BACKEND_URL | BACKEND_CONNECTION.md |
| Login fails | Check credentials, MongoDB | QUICK_SETUP.md |
| API errors | Check token, backend logs | BACKEND_CONNECTION.md |
| UI not loading | Check console errors | INTEGRATION_EXAMPLE.md |

## Quick Test Script

Copy-paste into browser console (F12):

```javascript
// Test API Service
import('./services/api.js').then(api => {
  window.testAPI = async () => {
    console.log('🔍 Testing API connection...');
    
    const tests = [
      { name: 'Status', fn: () => api.default.getStatus() },
      { name: 'News', fn: () => api.default.getNews() },
      { name: 'Shop', fn: () => api.default.getShop() },
      { name: 'Version', fn: () => api.default.getVersion() }
    ];
    
    for (const test of tests) {
      try {
        const result = await test.fn();
        console.log(`✅ ${test.name}:`, result);
      } catch (error) {
        console.error(`❌ ${test.name}:`, error.message);
      }
    }
    
    console.log('🎉 Test complete!');
  };
  
  window.testAPI();
});
```

## Support

If you're stuck:

1. Check this checklist
2. Review `QUICK_SETUP.md`
3. Check `BACKEND_CONNECTION.md` for API details
4. Look at `INTEGRATION_EXAMPLE.md` for code examples
5. Check console logs (F12) for errors

---

**Good luck! 🚀**

Everything should work if all checkmarks are complete.
