# TypeFlow

Native Flutter typing test for Android, iOS, Web, and desktop. The live website
reference is <https://typeflow-10.ai.studio/>. Its source and site behavior
could not be inspected from this environment, so the implementation currently
follows the requirements in the conversion brief and is not yet verified for
full website parity.

## Current functionality

- Responsive Flutter typing test screen with TypeFlow green branding.
- Random words, punctuation, numbers, sentence, paragraph, and custom text
  modes.
- Easy, medium, hard, and expert word lengths.
- 15, 30, 60, 120 second, and custom duration tests.
- Starts on the first typed character; updates elapsed time, WPM, accuracy,
  character feedback, and final results.
- Light and dark theme toggle.
- Bundled offline English word list in `assets/data/english_words.txt`.

The word list is a filtered SCOWL-derived system dictionary list, not the
website's dataset. Its license and attribution are in
`assets/data/SCOWL_LICENSE.txt`.

## Project layout

```text
assets/data/                English typing word list
lib/app/theme/              TypeFlow color and theme definitions
lib/features/typing_test/   Typing metrics and passage input
lib/main.dart               Responsive typing test interface
test/                       Widget and calculation tests
```

Run with `flutter pub get` and `flutter run` when a writable Flutter SDK and
the required platform toolchains are available.
