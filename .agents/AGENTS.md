# Mobile contributor rules

Apply these rules with the repository AGENTS.md. Read `docs/design/design.md`
before UI work. Preserve user edits and keep application changes in mobile.

- Theme, color, typography, spacing, radius, and motion tokens belong in
  `lib/app/theme/`. Outfit is bundled; do not fetch fonts at runtime.
- Shared controls belong in `lib/core/widgets/controls/`; navigation in
  `navigation/`; surfaces in `cards/`; animation helpers in `motion/`.
- Reuse shared controls with meaningful icons. Keep screen orchestration,
  feature widgets, data access, and domain models separate.
- Keep feature widgets under their feature's `presentation/widgets/` folder.
  Do not put API requests in shared UI or move domain state into widgets.
- Preserve guest reading and server authorization. Mobile remains reader-only.
- Run formatting, Flutter analysis, and relevant tests. Report actual outcomes.
- Never read or print secrets. Never stage, commit, or push. Provide manual
  one-file Conventional Commit command pairs in the handoff.

This directory is the mobile agent entry point; design policy is maintained in
`docs/design/` rather than duplicated here.
