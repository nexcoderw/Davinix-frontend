# Mobile design rules

Scope: Flutter only. This mobile-specific policy supersedes the earlier mobile
palette and typography in the repository design standard. Web is unchanged.

## Visual foundation

Use bundled Outfit throughout UI. Primary is `#500071` in both themes. Dark
background, surface, readable text, status colors, and paper-reader colors are
centralized in `lib/app/theme/app_theme.dart`. Lavender is a supporting accent;
use it for readable foreground accents on dark backgrounds, not as the primary
button fill. Use white text on the primary fill. No gradients, oversized glow,
decorative badges, fabricated counts, or generic promotional filler.

Light mode is the default for new installs; preserve an explicitly saved dark
mode preference. Buttons use a full pill shape, compact Outfit labels, and a
meaningful action icon. Inputs and selects explicitly inherit Outfit typography.
Onboarding introduces reading and community, never retired AI creation features.

Light page backgrounds are white; shared surfaces and foregrounds must use the
light palette rather than legacy dark constants. Button height is 60 pixels.
Onboarding artwork fills the viewport, with aligned white text over a readable
scrim and a fixed action footer. Reserve white foreground tokens for artwork
and filled primary actions, not normal light surfaces.

Type scale: display 24, heading 20, title 18/16, body 15/14, buttons 13.
Keep 48-pixel interactive targets even when the label is smaller. Support text
scaling, visible focus, screen-reader labels, and readable contrast. Do not use
font size reduction to hide overflow.

Use 4/8/12/16/24/32/48 spacing and existing radius tokens. Align content to a
consistent 16-pixel screen inset. Use restrained borders and surfaces. Glass is
appropriate over artwork when text remains readable; avoid blanket blur.

## Components and ownership

All application icons use the free Hugeicons stroke-rounded library through
`core/widgets/icons/app_icon.dart` and the semantic `AppIcons` catalog. Do not
introduce Material/Cupertino glyphs, text characters as icons, or runtime SVG
downloads. Keep icon color and disabled opacity inherited from IconTheme.
Use 16-pixel input icons within at least 48-pixel interactive targets. Center
prefix artwork inside its slot so minimum slot constraints do not stretch it.
Single-line inputs use a full pill border and a minimum 64-pixel field height;
validation messages may expand the form rather than clipping text.
Login, signup, forgot-password, and password-reset screens share
`core/widgets/layouts/auth_page_layout.dart`, including branding, readable
headings, a constrained form width, keyboard scrolling, and consistent spacing.

- `core/widgets/controls/app_button.dart`: primary/secondary actions with icons,
  loading feedback, and disabled interaction during submission.
- `core/widgets/controls/app_text_field.dart`: labelled, icon-bearing text input,
  validation, autofill, keyboard action, multiline and password support.
- `core/widgets/controls/app_select_field.dart`: typed, labelled form select with
  an icon and validation. Preserve stable selection keys when resetting forms.
- `core/widgets/navigation/`: top bar and bottom navigation, independently owned.
  Brand navigation contains the image logo and a labelled Sign in action for
  guests (Profile for signed-in readers). Avoid greeting text and extra header
  controls. Bottom navigation uses a floating reading dock with a travelling
  asymmetric bookmark behind the active icon, a lifted icon transition, and a
  fading active label. Retain tooltips and semantic labels for every destination.
  Transitions honor reduced motion and preserve 48-pixel touch targets.
  Center the compact capsule at 70% width, expanding only when needed to keep
  touch targets accessible on narrow screens. Use an 80-pixel dock, expanding for
  larger text. Keep animation finite and respect reduced motion. Guests see
  Home, Stories, and Communities; Profile appears only
  after sign-in, including in the reader and wide-screen navigation rail.
  Expanded dock tabs measure the active label using the rendered Outfit style
  and text scale. Do not reserve the longest label's width for every selection.
  Decorative overlap must not overlap tap regions; painting and highlights
  ignore pointer events. Keep inactive targets at least 48 pixels wide, with
  ellipsis only when the available screen width cannot fit the full label.
  Expanded dock circles and the active pill use the shared 8-pixel gap token;
  include these gutters in width calculations so visible items never overlap.
  Use focusable Flutter tap controls for the full destination region; visual
  SVGs and animations must not receive pointer events. Public tab routing must
  not wait for credential storage; private routes must still deny access when
  credential storage is unavailable.
- `core/widgets/cards/`: reusable card surfaces; feature card content stays in
  the feature's `presentation/widgets/` directory.
- `core/widgets/motion/`: short transitions that honor reduced motion.

`app_components.dart` exports extracted shared components for compatibility.
New code should import the relevant component directly. Do not add controls to
that compatibility file. Feature screens orchestrate state and navigation;
extract cohesive visual sections rather than growing a screen-sized UI module.

## Motion and behavior

Use a subtle 8-pixel entrance and fade (`AppReveal`) for newly loaded content.
Use existing 200/300-ms motion tokens; no looping decoration or delayed forms.
Respect the device's reduced-motion preference. Buttons, inputs, and selects use
icons that communicate their purpose; icons supplement labels, never replace
necessary text. Every action must navigate, submit, or explain its unavailable
state. Preserve loading, empty, failure, retry, and success states.

## Adoption

The foundation theme applies globally. Shared legacy buttons and fields now
delegate to separate component files. Community search, its action, and featured
card use the components; the editor uses the shared top bar. Remaining bespoke
feature layouts are migrated progressively as those screens are revised. Do not
claim every legacy control has been migrated.
