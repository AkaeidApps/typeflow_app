# Flutter Architecture

## Project status

This workspace itself is the Flutter project at `/home/akaid/typeflow_app`; it
already includes Android, iOS, Web, Linux, macOS, and Windows platform folders.
The supplied website URL could not be accessed from this environment, and no
website repository is present locally. This architecture records the current
native implementation and a practical direction for the remaining features.

## Current implementation

```text
assets/
  data/english_words.txt
lib/
  app/theme/typeflow_theme.dart
  features/typing_test/
    domain/typing_metrics.dart
    presentation/passage_controller.dart
  main.dart
test/
  typing_metrics_test.dart
  widget_test.dart
```

`TypingMetrics` is independent of widgets. `PassageController` owns character
feedback rendering. `TypingHomePage` currently owns passage generation, timer,
test controls, and results. Before adding more features, move session state and
word generation into testable domain services and move the current page to the
typing-test feature module.

## Target boundaries

```text
lib/
  main.dart
  app/
    app.dart
    routes/
    bindings/
    theme/
  core/
    constants/
    responsive/
    services/
    utils/
    widgets/
  data/
    datasets/
    local/
    models/
    repositories/
  features/
    home/
    typing_test/
    practice/
    lessons/
    games/
    statistics/
    leaderboard/
    keyboard_guide/
    settings/
    about/
    faq/
  shared/
    animations/
    branding/
    charts/
    components/
  l10n/
```

Typing calculations and session state stay independent of widgets. Features
depend on repository interfaces; local persistence sits behind those
interfaces. Navigation, theme tokens, and responsive primitives belong in
`app/` and `core/`.

## Dependencies and platform status

The current app uses Flutter's built-in state primitives and bundles its word
list. GetX, structured storage, charting, SVG, bundled fonts, sharing, and PDF
packages are not installed yet. Add them after the actual website behavior is
audited and compatible package versions can be confirmed.

Flutter 3.47.7 / Dart 3.13.5 was confirmed through a temporary writable SDK
entry under `/tmp`. Web and Linux release builds succeed. Android Gradle startup
could not obtain a usable wildcard IP in the sandbox after a default run hit the
read-only Gradle cache. iOS cannot be built on this Linux host. Automated tests
are authored but the runner cannot bind a localhost socket in this environment.

## Parity constraint

The live source URL remains the source of truth, but it could not be resolved by
the available web or shell tools. The current UI follows only the user's
conversion brief; it must not be treated as verified website parity.
