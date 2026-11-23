# Testing and verification

Format changed Dart files, run flutter analyze, and run tests relevant to changed
behavior from the mobile directory. Broaden to the full suite for shared-control,
theme, routing, authentication, or other cross-screen behavior changes.
Documentation-only changes need link/path and whitespace checks, not app builds.

Use repository and Riverpod overrides. Tests must not depend on live services,
network images, real payments, email providers, or private credentials. Assert
observable behavior: navigation, validation, submission prevention, permissions,
loading/empty/error recovery, keyboard access, and reader chapter transitions.

Preserve coverage for guest discovery, contextual sign-in, protected social
actions, recipient isolation, and reader-only navigation. Check animations with
reduced motion. Check layouts at narrow widths and larger text sizes when UI
changes. Use device or screenshot review for visual work when available.

Report each command's actual outcome. Distinguish passed checks from skipped,
blocked, interrupted, and not-run checks. Do not suppress failing tests or claim
device visual verification from static analysis alone.
