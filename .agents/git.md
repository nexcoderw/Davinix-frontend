# Git rules

Never run git add, commit, push, or other commands that change repository state.
Do not reset, checkout, clean, amend, rebase, or rewrite user changes. Read-only
status and diff checks are permitted. The mobile workspace is its own repository;
resolve the correct repository before inspecting changes.

Every added, modified, renamed, or deleted file requires one separate proposed
Conventional Commit. Include assets, licenses, generated files, rules, and tests.
Use type(scope): imperative summary, with types feat, fix, refactor, style, test,
docs, chore, perf, build, or ci. Describe the actual change without a final period.

In the final handoff, list every changed file, summarize the changes and checks
with observed results, and present explicit manual command pairs, for example:

```bash
git add "lib/core/widgets/controls/app_button.dart"
git commit -m "feat(ui): add shared action button"
```

Present commands for execution from inside the mobile repository. Use quoted
relative paths with `git add "path"`, then `git commit -m "message"`.
Do not include `-C mobile` or `--` in generated command pairs.

For deletion, stage the exact deleted path; for a rename, keep both paths in its
single proposed rename commit. The owner should verify that each staged scope
contains exactly the intended file or rename and passes diff --cached --check.
State explicitly that no Git commit or push was performed. Never include secrets
or unrelated working-tree changes in proposed commands.
