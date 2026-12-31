# CI/CD & Deployment Guide for Overmaps

This guide describes the automated continuous integration, security scanning, release creation, Android deployment, and Web deployment pipeline for **Overmaps** (`com.xicra.overmaps` / `https://overmaps.xicra.com`) using **GitHub Actions**, **Codacy**, **Codecov**, and **Gitleaks**.

---

## Table of Contents

1. [Pipeline Overview](#pipeline-overview)
2. [Workflows Reference](#workflows-reference)
3. [Firebase Configuration & Security](#firebase-configuration--security)
4. [Code Quality & Security Configs](#code-quality--security-configs)
5. [GitHub Actions Secrets & Variables](#github-actions-secrets--variables)
6. [Step-by-Step Setup for Each Secret](#step-by-step-setup-for-each-secret)
   - [Android Signing Keystore & Passwords](#a-android-signing-keystore--passwords)
   - [Google Play Service Account JSON](#b-google-play-service-account-json)
   - [Codecov Upload Token](#c-codecov-upload-token)
   - [Automatic GITHUB_TOKEN Permissions](#d-automatic-github_token-permissions)
   - [Web Hosting FTP Credentials (`overmaps.xicra.com`)](#e-web-hosting-ftp-credentials-overmapsxicracom)
7. [Executing a Release](#executing-a-release)
8. [Troubleshooting & Common Pitfalls](#troubleshooting--common-pitfalls)

---

## Pipeline Overview

```text
Pull Request / Push to master
 ├── test-coverage.yml   ──► dart analyze + flutter test --coverage ──► Codecov
 ├── secret-scan.yml     ──► Gitleaks (full git history, .gitleaks.toml)
 └── Codacy              ──► Static analysis (.codacy.yml)

Merge PR from release/<version> into master
 └── create-release.yml          ──► Creates GitHub Release <version> with auto notes
       ├── android-build-publish.yml ──► Builds signed AAB + uploads artifact + deploys to Google Play (internal)
       └── web-build-publish.yml     ──► Builds Flutter Web release + deploys to overmaps.xicra.com via FTP
```

All GitHub Actions in `.github/workflows/` are pinned to immutable 40-character commit SHAs followed by their version comment (`uses: owner/action@<sha> # vX`) for supply-chain security.

---

## Workflows Reference

### 1. `test-coverage.yml` — Tests & Coverage

- **Triggers:** `pull_request` and `push` to `master`.
- **Permissions:** `contents: read`.
- **Steps:**
  1. Checks out the repository.
  2. Installs Flutter (`stable`, with caching enabled).
  3. Runs `flutter pub get`.
  4. Runs `dart analyze`.
  5. Runs `flutter test --coverage`.
  6. Uploads `coverage/lcov.info` to **Codecov** using `secrets.CODECOV_TOKEN` (`fail_ci_if_error: true`).

### 2. `secret-scan.yml` — Secret Scan

- **Triggers:** `pull_request`, `push` to `master`, and `workflow_dispatch`.
- **Permissions:** `contents: read`.
- **Steps:**
  1. Checks out the full Git history (`fetch-depth: 0`).
  2. Runs `zricethezav/gitleaks:latest` with `--config="/repo/.gitleaks.toml" --no-banner --redact --verbose`.

### 3. `create-release.yml` — Create Release

- **Triggers:** `pull_request` (`types: [closed]`) targeting `master`.
- **Condition:** Only runs when `merged == true` and the head branch starts with `release/`.
- **Permissions:** `contents: write`.
- **Steps:**
  1. Extracts the version string by stripping the `release/` prefix (`${BRANCH_NAME#release/}`).
  2. Creates the GitHub Release via `gh release create "$VERSION" --target "$BASE_REF" --title "$VERSION" --generate-notes`.

### 4. `android-build-publish.yml` — Android Release Build & Publish

- **Triggers:**
  - `workflow_run` when `"Create Release"` completes with `conclusion == 'success'`.
  - `workflow_dispatch` for manual runs from the **Actions** tab.
- **Permissions:** `contents: read`.
- **Steps:**
  1. Checks out the repository.
  2. Sets up Java JDK `21` (`temurin`, compatible with AGP `9.3.1`).
  3. Sets up Flutter (`stable`, with caching enabled).
  4. Decodes `ANDROID_KEYSTORE_BASE64` into `android/app/upload-keystore.jks`.
  5. Generates `android/key.properties` with `storePassword`, `keyPassword`, `keyAlias`, and `storeFile=upload-keystore.jks` (resolved relative to `android/app/` by `file(keystoreProperties['storeFile'])` in `android/app/build.gradle`).
  6. Runs `flutter pub get` and `flutter build appbundle --release`.
  7. Uploads `build/app/outputs/bundle/release/app-release.aab` as the `app-release-aab` workflow artifact.
  8. Publishes the signed `.aab` to the `internal` track on Google Play Console (`package_name: com.xicra.overmaps`, `release_status: completed`).

Overmaps requires no API keys for maps or search, so the workflow does not need any additional runtime configuration secret files.

### 5. `web-build-publish.yml` — Web Release Build & Publish

- **Triggers:**
  - `workflow_run` when `"Create Release"` completes with `conclusion == 'success'`.
  - `workflow_dispatch` for manual runs from the **Actions** tab.
- **Permissions:** `contents: read`.
- **Steps:**
  1. Checks out the repository.
  2. Sets up Flutter (`stable`, with caching enabled).
  3. Runs `flutter pub get`.
  4. Runs `flutter build web --release --base-href /`.
  5. Syncs `./build/web/` to `overmaps.xicra.com` using `SamKirkland/FTP-Deploy-Action` (`ftps` by default, tracking changes with `.ftp-deploy-sync-state.json` without wiping unrelated server files).

---

## Firebase Configuration & Security

- **`android/app/google-services.json`** and **`lib/firebase_options.dart`** are **versioned directly in Git** so CI builds work without secret-injection steps.
- **`firebase.json`** stays ignored in `.gitignore`.
- **GCP / Firebase hardening checklist (`overmap-1503847389383`):**
  - Keep all Google Maps Platform APIs **disabled** in the Google Cloud project `overmap-1503847389383` (Overmaps uses OpenFreeMap and Nominatim exclusively).
  - Restrict Firebase client API keys (`AIza...`) in Google Cloud Console > **APIs & Services > Credentials**:
    - Android key: restrict to package name `com.xicra.overmaps` and your app signing / upload SHA-1 fingerprints.
    - Web key: restrict by HTTP referrers (your allowed domains).
    - API restrictions: restrict each key strictly to the Firebase APIs required by the app (e.g. Firebase Installations / Analytics / Crashlytics).

---

## Code Quality & Security Configs

- **`.codacy.yml`**: Excludes auto-generated files from static analysis:
  - `lib/l10n/app_localizations*.dart`
  - `macos/Flutter/GeneratedPluginRegistrant.swift`
  - `windows/runner/utils.cpp`
  - `linux/flutter/generated_plugin*`
  - `windows/flutter/generated_plugin*`
- **`.gitleaks.toml`**: Extends the default Gitleaks ruleset (`useDefault = true`) and allowlists only the public Firebase client config files (`lib/firebase_options.dart` and `android/app/google-services.json`). All other real secrets remain detected.
- **`.gitignore`**: Keeps `*.jks`, `*.keystore`, `/android/key.properties`, `firebase.json`, `coverage/`, `temp/`, `.cxx`, and `.kotlin` excluded from version control.

---

## GitHub Actions Secrets & Variables

Navigate to **GitHub Repository > Settings > Secrets and variables > Actions > Repository secrets**.

| Name | Type | Required By | Source / How to Obtain |
| :--- | :--- | :--- | :--- |
| `ANDROID_KEYSTORE_BASE64` | Base64 text | `android-build-publish.yml` | Base64 encoding of `upload-keystore.jks` stored in Bitwarden (*"Android signing"*) |
| `ANDROID_KEYSTORE_PASSWORD` | Text | `android-build-publish.yml` | `storePassword` stored in Bitwarden (*"Android signing"*) |
| `ANDROID_KEY_ALIAS` | Text | `android-build-publish.yml` | `keyAlias` stored in Bitwarden (*"Android signing"*, e.g. `upload`) |
| `ANDROID_KEY_PASSWORD` | Text | `android-build-publish.yml` | `keyPassword` stored in Bitwarden (*"Android signing"*) |
| `PLAY_STORE_SERVICE_ACCOUNT_JSON` | Base64 text | `android-build-publish.yml` | Base64 encoding of the Google Play deployer Service Account `.json` key |
| `FTP_SERVER` | Secret | `web-build-publish.yml` | FTP/FTPS hostname for `overmaps.xicra.com` (from your hosting provider) |
| `FTP_USERNAME` | Secret | `web-build-publish.yml` | FTP account username |
| `FTP_PASSWORD` | Secret | `web-build-publish.yml` | FTP account password |
| `FTP_SERVER_DIR` | Variable *(optional)* | `web-build-publish.yml` | Remote target directory ending in `/` (default: `/`, e.g. `/public_html/`) |
| `FTP_PROTOCOL` | Variable *(optional)* | `web-build-publish.yml` | Transfer protocol: `ftps` (default), `ftps-legacy`, or `ftp` |
| `CODECOV_TOKEN` | Text | `test-coverage.yml` | Repository Upload Token from `https://app.codecov.io/gh/xcarol/overmaps` |
| `GITHUB_TOKEN` | Automatic | `create-release.yml` | Provided automatically by GitHub Actions (do not create manually) |

No repository variables are mandatory; `FTP_SERVER_DIR` and `FTP_PROTOCOL` are optional overrides under the **Variables** tab.

---

## Step-by-Step Setup for Each Secret

### A. Android Signing Keystore & Passwords

1. Retrieve the signing credentials and `upload-keystore.jks` file from **Bitwarden** under the entry **"Android signing"**:
   - `upload-keystore.jks` (binary attachment)
   - `storePassword` → save as secret `ANDROID_KEYSTORE_PASSWORD`
   - `keyAlias` (e.g. `upload`) → save as secret `ANDROID_KEY_ALIAS`
   - `keyPassword` → save as secret `ANDROID_KEY_PASSWORD`
2. Encode `upload-keystore.jks` as a single-line Base64 string:

   ```bash
   base64 -w 0 upload-keystore.jks > keystore_b64.txt
   ```

3. Open `keystore_b64.txt`, copy the exact contents without trailing newlines or prompt characters (like Zsh's `%`), and save it as secret **`ANDROID_KEYSTORE_BASE64`**.
4. Delete `keystore_b64.txt` and any temporary copy of `upload-keystore.jks` outside your local ignored path.

*(If you ever need to create a brand-new upload keystore from scratch, use `keytool -genkey -v -keystore upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload`.)*

### B. Google Play Service Account JSON

You can either **create a dedicated Service Account** for Overmaps or **reuse an existing deployer Service Account** already invited to your Google Play Developer account.

#### Option 1: Create a new Service Account in GCP (`overmap-1503847389383`)

1. Open the [Google Cloud Console API Library](https://console.cloud.google.com/apis/library/androidpublisher.googleapis.com) and select project **`overmap-1503847389383`**.
2. Click **Enable** to turn on the **Google Play Android Developer API**.
   - *Critical:* If disabled, uploads fail with HTTP 403 (`SERVICE_DISABLED`).
3. Go to **IAM & Admin > Service Accounts > + Create Service Account**:
   - **Name:** `overmaps-play-deployer`
   - **ID:** `overmaps-play-deployer`
4. Click **Create and Continue**, then **Done**.
5. Click the created Service Account → **Keys** tab → **Add Key > Create new key > JSON**. A `.json` file downloads automatically.
6. Invite the Service Account email in [Google Play Console](https://play.google.com/console):
   - Go to **Users and permissions > Invite new users**.
   - Paste the Service Account email address.
   - Under **App permissions**, click **Add app** and select **Overmaps**.
   - Grant **Release to internal testing** and **Manage testing tracks**.
   - Click **Invite user**.
7. Encode the downloaded `.json` key to Base64:

   ```bash
   base64 -w 0 service-account.json > play_sa_b64.txt
   ```

8. Copy the contents of `play_sa_b64.txt` into the GitHub secret **`PLAY_STORE_SERVICE_ACCOUNT_JSON`**, then delete both local files.

#### Option 2: Reuse an existing Google Play deployer Service Account

If you already have a Service Account configured in your Google Play Developer account (with the *Google Play Android Developer API* enabled in its GCP project):

1. In [Google Play Console](https://play.google.com/console), go to **Users and permissions** and open the existing Service Account user.
2. Under **App permissions**, click **Add app** and select **Overmaps**.
3. Grant **Release to internal testing** and **Manage testing tracks**, then save changes.
4. Reuse the Base64-encoded JSON key of that Service Account as the GitHub secret **`PLAY_STORE_SERVICE_ACCOUNT_JSON`** in `xcarol/overmaps`.

### C. Codecov Upload Token

1. Sign in to [Codecov](https://app.codecov.io/gh/xcarol/overmaps) with your GitHub account.
2. Enable or open the repository **`xcarol/overmaps`**.
3. Go to **Settings** (or **Configuration**):
   - Copy the **Repository Upload Token** and save it as the GitHub secret **`CODECOV_TOKEN`**.
   - If the README badge requires a token, copy the badge URL/token shown on the **Badge** tab and update the Codecov badge in [README.md](../../README.md).

### D. Automatic `GITHUB_TOKEN` Permissions

- `GITHUB_TOKEN` is injected automatically by GitHub Actions — **do not create it manually**.
- Verify repository permissions under **Settings > Actions > General > Workflow permissions**:
  - Select **Read and write permissions** (or keep **Read repository contents and packages permissions** since `create-release.yml` explicitly declares `permissions: contents: write`).
  - Ensure **Allow GitHub Actions to create and approve pull requests** is set as desired.

### E. Web Hosting FTP Credentials (`overmaps.xicra.com`)

1. From your hosting control panel, collect the FTP credentials for `overmaps.xicra.com` and add them as **Repository secrets** (*Settings > Secrets and variables > Actions > Secrets*):
   - **`FTP_SERVER`**: FTP hostname (e.g. `ftp.xicra.com` or server hostname).
   - **`FTP_USERNAME`**: FTP username scoped to `overmaps.xicra.com`.
   - **`FTP_PASSWORD`**: FTP password.
2. *(Optional)* Under the **Variables** tab (*Settings > Secrets and variables > Actions > Variables*):
   - **`FTP_SERVER_DIR`**: Remote directory where `index.html` lives, **must end with `/`** (defaults to `/` if unset; set e.g. `/public_html/` or `/overmaps.xicra.com/` if the FTP user starts above the web root).
   - **`FTP_PROTOCOL`**: Defaults to `ftps` (explicit TLS). If your hosting server rejects TLS or uses implicit TLS, set `ftp` or `ftps-legacy`.
3. In Google Cloud Console > **APIs & Services > Credentials**, ensure the **Web** Firebase API key (`...cFGc`) allows HTTP referrer `https://overmaps.xicra.com/*` if you restrict it by referrer.

---

## Executing a Release

### Automated Flow (Recommended)

1. Increment the version and build number in `pubspec.yaml` (e.g. `version: 1.0.1+18`). Google Play rejects duplicate `versionCode` values.
2. Create a release branch named `release/<version>` (for example, `release/v1.0.1` or `release/1.0.1`).
3. Open a Pull Request from `release/<version>` into `master`.
4. Wait for **Tests & Coverage**, **Secret Scan**, and **Codacy** checks to pass.
5. Merge the Pull Request into `master`.
6. `create-release.yml` automatically creates the GitHub Release `<version>` with generated release notes.
7. `android-build-publish.yml` and `web-build-publish.yml` trigger automatically in parallel after `Create Release` succeeds:
   - Android builds the signed `.aab`, saves the `app-release-aab` artifact, and publishes it to the **Internal Testing** track on Google Play Console.
   - Web builds `flutter build web --release --base-href /` and syncs `./build/web/` to `overmaps.xicra.com` via FTP.

### Manual Flow (`workflow_dispatch`)

1. Go to **GitHub Repository > Actions**.
2. Select **Android Release Build & Publish** or **Web Release Build & Publish**.
3. Click **Run workflow**, select `master`, and confirm.

---

## Troubleshooting & Common Pitfalls

### 1. `Google Play Android Developer API has not been used in project... or it is disabled` (HTTP 403)

- **Cause:** The Android Publisher API is disabled in the GCP project owning the Service Account.
- **Fix:** Enable **Google Play Android Developer API** in [Google Cloud Console](https://console.cloud.google.com/apis/library/androidpublisher.googleapis.com), wait 3–5 minutes, and re-run the workflow.

### 2. `File google-services.json is missing`

- **Cause:** Firebase Gradle plugin cannot find `android/app/google-services.json`.
- **Fix:** Confirm `android/app/google-services.json` is not ignored in `.gitignore` and is committed to the repository.

### 3. Base64 Decoding Errors

- **Cause:** Trailing whitespace, line breaks, or terminal prompt characters (such as Zsh's `%`) pasted into the secret.
- **Fix:** Always redirect `base64 -w 0 <file> > output.txt`, copy from the file, and re-save the secret.

### 4. `Version code X has already been used`

- **Cause:** `pubspec.yaml` build number (`+<versionCode>`) was not incremented before building.
- **Fix:** Bump the `+<build>` number in `pubspec.yaml` and trigger a new release/build.

### 5. `This job was skipped` on Manual Run

- **Cause:** The job `if:` condition missed the `workflow_dispatch` branch.
- **Fix:** Ensure `android-build-publish.yml` retains `github.event_name == 'workflow_dispatch' || github.event.workflow_run.conclusion == 'success'`.

### 6. Gitleaks Fails on a Historical Commit

- **Cause:** `secret-scan.yml` scans the entire Git history (`fetch-depth: 0`).
- **Fix:**
  1. If the finding is a real or potentially active credential, **revoke/rotate it immediately**.
  2. Only after confirming a historical finding is revoked/deactivated or a confirmed false positive, add its exact fingerprint (`<commit>:<path>:<rule>:<line>`) to `.gitleaksignore` at the repository root.

### 7. Play Console Blocks Upload Due to `FOREGROUND_SERVICE*` Permissions

- **Cause:** Overmaps does not currently request any foreground service permissions, so no manifest overrides are needed right now. However, if a future Flutter plugin merges `FOREGROUND_SERVICE*` permissions into the APK/AAB, Google Play will reject API deployments until policies are declared or the permissions are stripped.
- **Fix:** Add `tools:node="remove"` entries for the unwanted `FOREGROUND_SERVICE*` permissions in `android/app/src/main/AndroidManifest.xml`, and discard any stuck draft release in **Google Play Console > Testing > Internal testing**.
