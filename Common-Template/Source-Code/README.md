# Source-Code

The React Native app is in `mobile/`. The existing Flutter sources and build
outputs are retained for repository compatibility and are no longer the app stack.

```powershell
cd mobile
npm install
npm run typecheck
npm run web
npm run android
```

Copy `mobile/.env.example` to `.env` and configure Supabase/Auth and FastAPI
values only as local environment variables. Never commit credentials.

