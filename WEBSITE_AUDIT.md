# Website Audit

## Audit scope and result

Audit date: 2026-12-09  
Requested live source: <https://typeflow-10.ai.studio/>  
Available local source: this workspace, `/home/akaid/typeflow_app`

The workspace contains a default Flutter starter project and no website source.
The repository scan found no `package.json`, React/TypeScript application,
website routes, website components, source datasets, or website-specific assets.
The only Dart application file is the generated counter demo in `lib/main.dart`.
The only test is the generated counter smoke test in `test/widget_test.dart`.

The provided live website URL was also inaccessible from the web inspection tool,
and a direct request from the shell failed at DNS resolution. The requested site
is therefore not auditable from this environment. No feature behavior, formula,
route, design detail beyond the values in the conversion prompt, or source asset
has been inferred as fact.

## Evidence inspected

- Top-level project files and directories.
- All project files through four directory levels.
- Dart application and generated widget test.
- `pubspec.yaml` and current dependencies.
- Nearby directories for a TypeFlow-named website project and common web app
  manifests (`package.json`, Vite and Next.js config, and `tsconfig.json`).
- The supplied live URL, using the web inspection tool and a direct shell
  request.

No TypeFlow website repository or matching web manifest was found in the
workspace or nearby project directories; the supplied URL could not be resolved
from this environment.

## Website facts available from the conversion brief only

The prompt describes these features, but their implementation details have not
been verified against source:

- Typing test, practice, lessons, games, statistics, leaderboard, keyboard
  guide, settings, history, charts, and informational pages.
- Light and dark themes and the `#0BE881` / white brand colors.
- Local browser storage, animations, responsive breakpoints, and test formulas.

These are requirements to inspect, not audited implementation facts. In
particular, the exact WPM/CPM/accuracy formulas, test lifecycle, generated word
lists, lesson progression, game mechanics, page routes, and persistence schema
remain unknown.

## Source needed to continue source-driven parity work

Provide or add the complete website repository to an accessible path (including
its source, package manifest, datasets, assets, and lockfile). Once present,
audit each route and interactive feature before implementing its counterpart.
