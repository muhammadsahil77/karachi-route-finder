# Build Karachi Route Finder APK using only an Android phone

This project is Flutter source code. It is not an APK yet. A cloud build through GitHub Actions can compile it without installing Android Studio or Flutter on your phone.

## Phone-only steps
1. Download and extract `karachi_route_finder_flutter_v1_phone_build.zip` on your Android phone.
2. In Chrome, open https://github.com and create a free account/sign in.
3. Create a **public** repository named `karachi-route-finder` (public is easiest for GitHub Actions on a free account; do not upload private/personal data).
4. Open the new repository, choose **Add file → Upload files**. Upload the extracted project files and folders: `lib`, `assets`, `pubspec.yaml`, `README.md`, and `.github` (including `.github/workflows/build-apk.yml`). If Android's file picker hides `.github`, create that workflow file directly on GitHub: Add file → Create new file, enter `.github/workflows/build-apk.yml`, then paste the contents from the local file.
5. Commit the upload to the `main` branch. The workflow should start automatically. Alternatively open the repository's **Actions** tab, select **Build Android APK**, then **Run workflow**.
6. Wait for the workflow to finish with a green check. Open that run, scroll to **Artifacts**, and download `karachi-route-finder-apk`.
7. Extract the downloaded artifact ZIP. It contains `app-release.apk`. Tap it to install. Android may ask you to allow installs from your browser/files app.

## Important
- Keep the repository public only if you are comfortable sharing this source code. The bus-route information is intended to be public, but do not upload secrets or personal information.
- This APK is a testing build. It is not yet a Play Store release: Play signing, privacy policy, store listing, testing requirements, and Play Console registration still need to be completed.
- The current app uses route data bundled locally. New routes require updating `assets/routes.json` and rebuilding. Firebase live updates are a later feature.
- Check route spellings and details before public launch. The app does not provide live bus tracking or verified map navigation.
