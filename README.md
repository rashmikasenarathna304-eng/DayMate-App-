# DayMate Flutter project

This is a starter Flutter source project for the DayMate student app.

## Build on GitHub
1. Upload the contents of this ZIP to a GitHub repository.
2. Open **Actions**.
3. Select **Build DayMate APK** and run the workflow, or push to `main`.
4. Download the `daymate-release-apk` artifact after the workflow succeeds.

## Supabase setup
Add your Supabase project URL and anon key to `lib/config/app_config.dart`, or build with:
`--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`

Do not put a Supabase service-role key in a mobile app. Use only the anon/public key with suitable Row Level Security policies.

## Note
This ZIP contains the Flutter application source and a GitHub Actions workflow. The workflow generates the Android platform project before building, so the Android Gradle files are created in the runner.
