# Coding standards

Use Dart null safety, immutable models, typed JSON parsing, and explicit errors.
Prefer small cohesive methods and constructor/provider injection at I/O edges.
Use existing Riverpod, GoRouter, and Dio conventions; do not add a state library
or dependency without a concrete need and license/compatibility review.

Widgets compose UI; repositories perform API work. Business rules and access
decisions remain authoritative on Django. Use ready versioned endpoints only.
Do not fabricate successful writes, balances, reader counts, or social state.

Dispose controllers, focus nodes, subscriptions, timers, and media tracks.
Check mounted after async work before using widget context or setState. Prevent
duplicate submissions and provide recoverable feedback on failures. Do not
swallow exceptions or expose raw stack traces to users.

Reuse theme tokens and shared controls. Every new button, input, and select
includes a meaningful icon and accessible text. Handle keyboard actions,
validation, loading, disabled state, text scaling, and reduced motion.
Comments explain intent or constraints; avoid narrating obvious code.

Keep mobile for reading and community interaction. Do not expose writing,
publication, retired AI generation, or credit-purchase flows.
