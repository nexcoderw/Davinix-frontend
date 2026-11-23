# Folder structure

Use feature-first architecture. Follow existing package boundaries:

```text
mobile/
  AGENTS.md                   # Discoverable instruction entry point
  .agents/                    # Mobile contributor rules
  assets/fonts/               # Bundled fonts and licenses
  assets/images/              # Runtime artwork
  lib/
    app/                      # Bootstrap, router, global theme
      router/
      theme/
    core/                     # Shared infrastructure and neutral UI
      auth/
      config/
      network/
      storage/
      widgets/
        controls/
        navigation/
        cards/
        motion/
    features/<feature>/
      data/                   # API adapters, parsing, repositories
      domain/                 # Entities and repository contracts
      presentation/
        screens/              # Route entry widgets
        widgets/              # Feature-owned visual sections
        providers/            # Riverpod state and orchestration
  test/                       # Deterministic automated tests
  android/ ios/               # Native integration and permissions
```

Keep existing platforms and generated files intact. Do not hand-edit generated
plugin registrants. Preserve established imports during incremental migration;
move related files only when necessary for the current feature.

Shared UI must not import features. Domain models must not depend on widget
context. Presentation consumes providers/repositories rather than Dio directly.
Only promote a feature widget into core when it has a clear reusable contract.
Do not create generic helpers, services, or utils directories as dumping grounds.
