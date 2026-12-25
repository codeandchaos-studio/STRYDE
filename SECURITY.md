# Security Policy

## Local-First Privacy Model

STRYDE stores workout plans, meal logs, water intake, body measurements, profile details, and custom photos strictly inside Android private app storage on the user's device. There are no accounts, no cloud sync, no ads, and no analytics or tracking endpoints.

Uninstalling the app removes all local user data from the device.

## Network Permission Scope

Android `INTERNET` and `REQUEST_INSTALL_PACKAGES` permissions are used solely to:

1. Check `https://api.github.com/repos/codeandchaos-studio/STRYDE/releases/latest` for newer official releases.
2. Download the matching signed release APK when the user explicitly taps **Update Now**.

No user data, logs, or device identifiers are transmitted outside the phone.

## Release Integrity & Verification

Official Android releases are signed with a consistent release keystore and accompanied by `SHA256SUMS.txt` on the GitHub Releases page. Users may verify downloaded APKs against the published checksums before installing.

## Reporting a Security Issue

Please report suspected security issues or defective release binaries directly through the contact details listed on `https://codeandchaos.dpdns.org/`. Do not publish exploit details publicly before a patched release is available.
