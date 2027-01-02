# Security Policy

STRYDE is engineered by **CODE & CHAOS** (`https://codeandchaos.dpdns.org/`) as a local-first, zero-telemetry Android application.

## Local-First & Zero-Telemetry Architecture

- **No Accounts or Cloud Servers:** There are zero sign-up walls, zero login screens, zero cloud sync services, zero ad SDKs, and zero analytics or tracking endpoints.
- **Exact Local Data Locations:**
  - App profile, workout logs, meal logs, water intake, weekly check-ins, measurements, and settings are stored in a single private file inside Android internal app storage: `getApplicationDocumentsDirectory()/stryde_data.json`.
  - Weekly progress photos (`Front`, `Back`, `Side`) are copied into a private subfolder alongside it: `getApplicationDocumentsDirectory()/checkins/`.
  - Home screen widget display values are cached locally inside Android private `SharedPreferences` (`stryde_widget_prefs`).
- **Clean Uninstall:** The Android manifest sets `android:allowBackup="false"`, preventing automatic cloud backups of personal health data. Uninstalling STRYDE permanently removes all local data and photos from the device.
- **Schema-Safe Updates:** Installing a newer official release preserves existing `stryde_data.json` data and progress photos without wiping prior history.

## Verified Android Permissions

Every permission declared in `android/app/src/main/AndroidManifest.xml` serves one explicit purpose:

| Permission | Purpose |
|---|---|
| `POST_NOTIFICATIONS` | Delivers local daily summary alerts and missed Sunday Body Check-In reminders. |
| `VIBRATE` | Provides optional haptic feedback when rest timers finish. |
| `INTERNET` | Used solely to check `https://api.github.com/repos/codeandchaos-studio/STRYDE/releases/latest` and download an official signed update when you tap **Update Now**. |
| `REQUEST_INSTALL_PACKAGES` | Hands off a downloaded official release package to Android's built-in installer after explicit user approval. |

No workout data, meal logs, body measurements, photos, or device identifiers ever leave the phone.

## Verifying Release Integrity

Official Android builds are signed with a consistent CODE & CHAOS release keystore and published alongside `SHA256SUMS.txt` on the official portal and verified release page:

- Official Portal: `https://stryde.codeandchaos.dpdns.org/`
- Verified Releases: `https://github.com/codeandchaos-studio/STRYDE/releases/latest`

Compare the SHA-256 hash of your downloaded file against the published `SHA256SUMS.txt` entry before installing:

- On Windows (PowerShell): `Get-FileHash <filename> -Algorithm SHA256`
- On macOS / Linux: `sha256sum <filename>`

## Reporting a Vulnerability

If you discover a security concern, defective release binary, or privacy defect, send a private report to:

- Email: `codeandchaos.studio@gmail.com`

Include the app version (shown in `Settings -> About`), Android version, clear reproduction steps, and any supporting logs. Please do not publish exploit details publicly before a patched release is available.
