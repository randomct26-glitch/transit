# Source-Code/

The Flutter application lives here. All `flutter` commands run from this folder.

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter build apk --release
```

## Transitzone environment configuration

Copy `dart_defines.example.json` to `dart_defines.json`, replace the placeholder
values, and run Flutter with:

```powershell
flutter run --dart-define-from-file=dart_defines.json
flutter build apk --release --dart-define-from-file=dart_defines.json
```

`dart_defines.json` is ignored by Git. Supabase and API credentials must never be
committed. Use the Supabase anon key only in the client; keep service-role secrets
on FastAPI or Supabase server-side services.

## Starting a new project here

If this folder is empty, scaffold the app in place:

```powershell
flutter create . --project-name transitzone --org com.transitzone --platforms=android,web
```

