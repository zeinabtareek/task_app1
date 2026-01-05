# Android Google Sign-In Setup Guide

## Package Name
```
com.example.task_app
```

## SHA-1 Certificate Fingerprint (Debug)
```
6E:85:BA:EB:F0:91:E9:AF:85:EE:1A:42:A1:1C:46:9C:F3:E1:0C:19
```

## Steps to Get Android Client ID

### 1. Add Android Client to Google Cloud Console

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Navigate to **APIs & Services** → **Credentials**
3. Find your OAuth 2.0 Client ID (or create a new one)
4. Click **Edit** or **+ CREATE CREDENTIALS** → **OAuth client ID**
5. Select **Android** as the application type
6. Fill in:
   - **Package name**: `com.example.task_app`
   - **SHA-1 certificate fingerprint**: `6E:85:BA:EB:F0:91:E9:AF:85:EE:1A:42:A1:1C:46:9C:F3:E1:0C:19`
7. Click **Create**
8. Copy the **Client ID** (format: `xxxxx-xxxxx.apps.googleusercontent.com`)

### 2. Update Environment Configuration

After getting your Android Client ID, update `lib/core/config/env.dart`:

```dart
static const String googleAndroidClientId = 'YOUR_CLIENT_ID_HERE.apps.googleusercontent.com';
```

### 3. For Release Builds (Production)

If you need to create a release keystore and get its SHA-1:

1. Generate a release keystore (if you don't have one):
```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

2. Get the SHA-1 fingerprint:
```bash
keytool -list -v -keystore ~/upload-keystore.jks -alias upload
```

3. Add this SHA-1 to Google Cloud Console as well (as an additional Android client or update the existing one)

## Additional Notes

- The debug SHA-1 works for development/testing
- For production builds, you'll need to add the release keystore SHA-1
- You can add multiple SHA-1 fingerprints to the same OAuth client ID
- The Android Client ID is different from the Web Client ID

## Troubleshooting

If Google Sign-In doesn't work:
1. Verify the package name matches exactly: `com.example.task_app`
2. Verify the SHA-1 fingerprint is correct
3. Wait a few minutes after adding to Google Cloud Console (propagation delay)
4. Check that the OAuth consent screen is configured
5. Ensure Google Sign-In API is enabled in Google Cloud Console
