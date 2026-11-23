# File structure

- Use lower_snake_case.dart filenames and UpperCamelCase types. Name files after
  their primary responsibility: story_reader_screen.dart, story_header.dart,
  story_repository.dart, or story_providers.dart.
- Keep route screens focused on layout composition and state orchestration.
  Extract headers, cards, forms, and dialogs into named widgets in their own
  files when they have independent behavior or a reusable visual responsibility.
- Keep top and bottom navigation separate. Buttons, inputs, selects, surfaces,
  and motion helpers each have their own component files.
- Prefer one primary public widget/type per file. Small private implementation
  helpers may stay with their owner; do not split trivial code artificially.
- Split a file when distinct responsibilities accumulate; line count is a review
  signal, not a reason to scatter a cohesive implementation.
- Order imports as Dart SDK, packages, then local imports; format with Dart.
  Use final fields, const constructors, typed public APIs, and clear names.
- Do not append controls to app_components.dart. It remains a compatibility
  export surface while existing callers migrate to specific component imports.
- Update imports, exports, routes, tests, and asset declarations when moving a
  file. Remove stale references and avoid circular exports.
