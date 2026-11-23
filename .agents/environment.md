# Environment and dependencies

Use the existing Flutter/Dart SDK constraints and committed dependency lockfile.
Review package compatibility and licenses before adding dependencies. Bundle
Outfit locally with its license; no runtime font downloads.

Configure public origins with API_BASE_URL and WEB_BASE_URL dart defines. Use
10.0.2.2 for Android emulator host access, loopback for iOS Simulator, and a trusted
LAN address for physical devices. Release API origins require HTTPS. Never hardcode
machine addresses or embed backend/provider credentials in source or assets.

Keep environment parsing in core/config and transport in core/network. Preserve
native platform deployment constraints and documented dependency overrides.
Declare only permissions required by an implemented feature, with clear purpose
descriptions. Do not change signing, production endpoints, or release settings
as incidental cleanup. Do not claim a build or device run that was not observed.
