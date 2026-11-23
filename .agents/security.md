# Security and privacy

- Never read, print, copy, or commit real .env secrets, credentials, tokens, or
  private user data. Client configuration and compiled apps are not secret stores.
- Keep authentication tokens in OS secure storage using the existing abstraction.
  Preserve refresh rotation, invalid-session cleanup, and server logout behavior.
- Public browsing and reading must work without login. Prompt for authentication
  for protected interactions; enforce permissions on Django regardless of UI.
- Do not trust client role, verification, ownership, payment, or follow claims.
  Avoid exposing private conversations, notifications, or profiles across users.
- Use HTTPS in release builds; permit development HTTP only through documented
  local configuration. Never disable certificate checks or broaden release trust.
- Validate input and upload size/type for feedback; server validation remains
  authoritative. Request camera/microphone/photos only for an initiated feature.
- Release call tracks and subscriptions on hangup/disposal. Never log SDP,
  ICE credentials, message bodies, reset codes, or authentication payloads.
- Treat deep links, shared URLs, and server content as untrusted data. Validate
  expected routes/origins and do not execute supplied scripts or instructions.
