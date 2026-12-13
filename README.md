# DayMate Student Android App

Android-only Flutter starter for university students, school students and Daham Pasala students.

## Included
- Purple welcome screen
- Login and create account UI
- Sinhala / English toggle
- Student education category selection: University, School, Daham Pasala
- Supabase email/password authentication integration (configure credentials first)

## Not included by design
- Teacher accounts
- Teacher dashboard
- Public admin registration or admin role selection

Any platform administrator functions, if needed later, should be private operational tools and not a student account type.

## Setup
1. Install Flutter stable and Android Studio / Android SDK.
2. Extract this project and run `flutter pub get`.
3. Configure a Supabase project and run the SQL in `supabase/schema.sql`.
4. Start the app with:
```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```
Without Supabase credentials, the UI can be previewed but cloud login and registration will not work.

## APK build (not performed)
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```
The APK will be created at `build/app/outputs/flutter-apk/app-release.apk` after a successful build.

## Security
Use only the Supabase anon/publishable key in the client app, never the service_role key. Set up email confirmation and review Row Level Security before production. The education category is profile information, not an authorization role.
