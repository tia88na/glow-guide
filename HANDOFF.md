# GlowGuide — UI work package

This describes the work that can be done in parallel with the camera and face
tracking code, without touching it.

## What this app is

A makeup coach. The user picks a look, and the app shows, step by step, where
to apply each product — first on a mannequin face chart, then on their own face
through the live camera with guide lines locked to their facial landmarks.

## Scope of this package

Build the screens with **mock data only**. No camera, no face mesh, no
permissions. Every screen must render and navigate on its own.

### Screens

1. **Onboarding / scan result** — shows the detected `FaceProfile`
   (face shape, eye shape, skin type, undertone) as four cards, plus two advice
   cards. A "Scan again" and a "Continue" button. Use a placeholder image where
   the camera preview will go.
2. **Home** — greeting, a "resume where you left off" card with a progress bar,
   a grid of look cards, two shortcut buttons, bottom navigation.
3. **Look list / detail** — all looks, filterable; a look shows its step count,
   difficulty and the products it needs.
4. **My products** — the user's `UserProduct` list grouped by category, with
   search, add and remove. Products the user does not own should visibly affect
   which steps a look will show.
5. **Step screen** — the core screen. Step title, instruction, product chip,
   zone chip, progress dots, previous/next buttons, and a large area reserved
   for the face view. For now put a static placeholder image there.
6. **Eye guide** — eye shape selector, named eyeliner styles ranked by fit for
   the selected eye shape, two tips, and two sliders for the desired face
   proportions.

### Rules

- Work only inside `lib/ui/`. Create subfolders as needed.
- Do not edit `pubspec.yaml`, anything under `android/` or `ios/`, or any file
  outside `lib/ui/`. If a package is needed, ask first.
- Use the types in `lib/models/look.dart` as given. Do not change that file;
  propose changes instead.
- Load mock looks from `assets/looks/*.json`, same shape as
  `clean_girl.json`. Write a parser for it in `lib/ui/data/`.
- Work on a branch named `feature/ui`. Open a pull request when a screen is
  done; do not push to `main`.

### Where this meets the other half

The step screen's face area will later hold the live camera widget. Keep it as
a single widget with a fixed aspect ratio, so swapping the placeholder for the
real one is a one-line change.

The `FaceProfile` shown on the scan screen will come from the analysis code.
Until then, build it from a hard-coded instance.

### Design reference

The six screens exist as a design canvas with colours, spacing and type already
decided. Match it rather than inventing a new visual language.
