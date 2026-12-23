# TechHub+ Android Release Signing Guide

Release builds (`assembleRelease` / `bundleRelease`) require a dedicated upload keystore and **never** fall back to the debug keystore.

## Option 1: Environment Variables (Recommended for CI/CD)

Set these four variables in your shell or CI secret store before running a release build:

| Variable | Description |
|---|---|
| `TECHHUB_KEYSTORE_PATH` | Path to `.jks` / `.keystore` file (absolute, or relative to `android/`). |
| `TECHHUB_KEYSTORE_PASSWORD` | Keystore password. |
| `TECHHUB_KEY_ALIAS` | Upload key alias (for example `upload`). |
| `TECHHUB_KEY_PASSWORD` | Key password. |

Example (PowerShell):

```powershell
$env:TECHHUB_KEYSTORE_PATH = "C:\secrets\techhub-upload-keystore.jks"
$env:TECHHUB_KEYSTORE_PASSWORD = "<keystore-password>"
$env:TECHHUB_KEY_ALIAS = "upload"
$env:TECHHUB_KEY_PASSWORD = "<key-password>"

flutter build appbundle --release `
  --dart-define=APP_ENV=prod `
  --dart-define=API_BASE_URL=https://<your-production-api-domain>/api/v1
```

## Option 2: Local `android/key.properties` (Untracked)

1. Generate an upload keystore **outside** the repository (or in an ignored location):

```powershell
keytool -genkey -v `
  -keystore C:\secrets\techhub-upload-keystore.jks `
  -storetype JKS `
  -keyalg RSA `
  -keysize 2048 `
  -validity 10000 `
  -alias upload
```

2. Copy `android/key.properties.example` to `android/key.properties` and fill in your values.
3. Verify `git status` shows neither `android/key.properties` nor any `.jks`/`.keystore` file.
4. Keep an offline encrypted backup of the upload keystore and enable **Google Play App Signing** in Play Console.
