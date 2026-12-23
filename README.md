# NEXO — Flutter starter

This is the first UI prototype for an Android + iOS offline-messaging app.

## Run
1. Install Flutter SDK.
2. In this folder run: `flutter pub get`
3. Run on a simulator or device: `flutter run`

## Current scope
- Arabic RTL interface
- Black + purple visual identity
- Chat list, chat screen, nearby-devices screen, profile screen
- Local demo messages only (in-memory)

## Important
This starter does NOT yet send messages between phones. The nearby-device discovery and offline transport are placeholders.

A real cross-platform offline transport needs a separate implementation and device testing:
- Android: nearby connections / Wi-Fi Direct / BLE options
- iOS: Multipeer Connectivity (Bluetooth + peer-to-peer Wi-Fi; iOS-specific)
- Cross-platform discovery, pairing, message framing, retries, identity, encryption, and background limitations

Android Wi-Fi Direct and Apple's Multipeer Connectivity are not the same API, so a shared Flutter UI does not automatically provide one universal radio protocol. The transport layer should be implemented behind a common Dart interface with native platform channels or a vetted plugin, then tested on physical Android and iPhone devices.
