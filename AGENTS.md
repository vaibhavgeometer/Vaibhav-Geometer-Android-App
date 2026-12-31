# Agent Workflow Rules

## Git & Releases
- Always commit and push verified changes directly to `main`.
- After every update to the app:
  1. Bump the version in `pubspec.yaml` (`version: X.Y.Z+BUILD`) and `lib/src/constants.dart` (`AppConstants.appVersion`).
  2. Run `flutter analyze` and `flutter test` to verify changes.
  3. Commit and push to `main`.
  4. Create and push a matching `vX.Y.Z` tag so `.github/workflows/android-build.yml` builds the release APK and publishes a new GitHub Release.
