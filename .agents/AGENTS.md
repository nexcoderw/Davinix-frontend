# Mobile contributor rules

These rules apply to the Flutter workspace and supplement the repository's
AGENTS.md. Mobile-specific contributor policy lives only in `.agents/`.
Do not recreate a mobile `docs/` directory. Shared product inventories and API
contracts remain in the repository documentation outside this workspace.

Read the relevant documents before editing:

- [Folder structure](folder-structure.md): ownership and dependency boundaries.
- [File structure](file-structure.md): naming, module size, and extraction.
- [Design](design.md): Outfit, color tokens, components, icons, and motion.
- [Coding standards](coding-standards.md): Dart, Flutter, and state conventions.
- [Security](security.md): authentication, privacy, uploads, and calls.
- [Environment](environment.md): configuration and platform permissions.
- [Testing](testing.md): verification and regression requirements.
- [Git](git.md): repository safety and manual commit handoff.

## Workflow

1. Inspect the working tree and preserve unrelated changes, including existing
   deleted files. Do not infer that existing deletions belong to the task.
2. Keep changes inside mobile unless the user authorizes another workspace.
3. Inspect existing components and endpoint contracts before adding code.
4. Keep mobile reader-only and preserve public browsing with contextual sign-in.
5. Implement loading, empty, error/retry, and success behavior where relevant.
6. Format changed Dart, analyze, and run relevant tests; report observed results.
7. List every changed file, summarize behavior and limitations, and provide the
   manual one-file commit commands required by git.md. Never execute them.

Keep rules concise and update the relevant file when conventions change. Avoid
duplicating policy across files or describing planned work as implemented.
