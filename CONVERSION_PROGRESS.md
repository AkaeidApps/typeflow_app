# Conversion Progress

Updated: 2026-12-09

## Phase status

| Phase | Status | Notes |
|---|---|---|
| 0. Website audit | Blocked on access | The supplied URL could not be resolved by shell or web inspection; no local website repository exists. See `WEBSITE_AUDIT.md`. |
| 1. Flutter setup | Partial | Existing platforms retained; current app remains package-light pending SDK/package resolution. |
| 2. Branding/design system | Partial | Added prompt-specified green/white design tokens, light/dark themes, and native TypeFlow test shell. Source logo/fonts remain unavailable. |
| 3. Responsive page conversion | Partial | Implemented a responsive typing test surface. Other pages/routes remain unaudited and unimplemented. |
| 4. Typing engine | Partial | Implemented timer start, restart, modes, difficulty-driven word selection, custom passage, and live character styling. Website-specific behavior remains unaudited. |
| 5. Calculation engine | Partial | Added isolated WPM, gross WPM, CPM, accuracy, incorrect and extra character calculations. Exact website formulas remain unaudited. |
| 6. Animations | Not started | Source animation details and reduced-motion behavior are unavailable. |
| 7. Results dashboard | Not started | Source result fields and presentation are unavailable. |
| 8. Practice center | Not started | Source exercises and progression rules are unavailable. |
| 9. Typing games | Not started | Original game mechanics are unavailable. |
| 10. Keyboard visualization | Not started | Source keyboard guide and layout support are unavailable. |
| 11. Statistics/history | Not started | Source storage schema and statistics rules are unavailable. |
| 12. Leaderboard | Not started | Source leaderboard behavior is unavailable. |
| 13. Settings/themes | Not started | Source settings and defaults are unavailable. |
| 14. Local data/storage | Not started | Existing website persistence behavior is unavailable. |
| 15. Architecture | Partial | Added theme and typing metrics/passage-controller modules. Broader feature architecture remains to be built. |
| 16. Platform requirements | Not started | Generated platform projects exist; no TypeFlow-specific work is implemented. |
| 17. Performance/quality | Not started | App remains the generated demo. |
| 18. Testing/builds | Partial | `flutter analyze` clean; Web and Linux release builds succeeded. Metric smoke check passed. `flutter test` was blocked because the sandbox denies localhost socket binding. Android Gradle startup could not bind a usable wildcard IP even after moving Gradle home into `/tmp`; iOS requires macOS. |
| 19. Feature parity audit | Not started | Tracking table is in `FEATURE_PARITY_CHECKLIST.md`; all source features remain unaudited. |

## Completed work

- Inspected the available project files and confirmed that the Flutter app is
  still the generated counter starter.
- Searched nearby project directories for a TypeFlow website and common React/
  TypeScript manifests; none were found.
- Created the website audit, feature parity checklist, architecture note, and
  this progress tracker without inventing website behavior.
- Replaced the generated counter demo with a native TypeFlow typing test
  increment and added a bundled 10,000-word English word list.
- Added dedicated typing metrics tests and a Flutter widget smoke test.
- Formatted the Dart implementation. `flutter analyze` reports no issues.
- Built release Web and Linux targets successfully.
- Authored Flutter widget and metric tests. The test runner could not bind its
  localhost server socket in the sandbox, so no test cases executed.
- Ran a direct Dart smoke check of WPM, gross WPM, CPM, and accuracy; it passed.
- Attempted Android release build with the default and a writable temporary
  Gradle home. The default cache was read-only; the temporary home reached
  Gradle startup but the sandbox provided no usable wildcard IP. iOS was not
  built on this Linux host.

## Next step

Restore network/DNS access to the supplied website URL (or add its source tree
locally) so Phase 0 can be completed against the actual site. Permit test
localhost socket binding and Gradle cache writes to run the remaining
validation. Continue with the native routes, practice, lessons, games, history,
statistics, keyboard guide, settings persistence, and exports.
