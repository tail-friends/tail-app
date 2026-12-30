# Tail Friends iOS

This directory contains the initial SwiftUI application shell. It targets iOS 17 and later and uses only Apple SDK frameworks.

## Open and verify

Open `TailFriends.xcodeproj` in Xcode and select the shared `TailFriends` scheme. From the repository root, the equivalent simulator checks are:

```sh
xcodebuild -project ios-app/TailFriends.xcodeproj -scheme TailFriends -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
xcodebuild -project ios-app/TailFriends.xcodeproj -scheme TailFriends -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO test
```

The app bundle identifier `com.example.tailfriends.ios` is provisional and exists only to make the project buildable before the production identifier is confirmed. Replace it before distribution. No team signing, credentials, or release workflow are configured.

## Server

The server origin comes from the `TAIL_API_BASE_URL` build setting (HTTPS origin only, without `/api/v1`). Override it with `xcodebuild ... TAIL_API_BASE_URL=https://...`.

A normal launch uses the server species list. Debug launch arguments:

- `--preview-species-api`: registration screen with the real server list
- `--preview-species-api-stub`: fake responses for UI tests; the first request fails
- other `--preview-` arguments: sample data only, no requests
