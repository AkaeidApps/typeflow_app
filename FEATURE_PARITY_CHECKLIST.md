# Feature Parity Checklist

Status meanings: **Not audited** means the website source is unavailable;
**Not implemented** means no Flutter feature exists yet; **Verified** requires
source comparison and a passing relevant test.

| Website feature | Flutter implementation | Status | Test result |
|---|---|---|---|
| Home / typing test | Native timed typing test with live character feedback and results | Partial; website behavior not audited | `flutter analyze` clean; test added, runner blocked by sandbox socket restriction |
| Typing practice | None | Not audited; not implemented | None |
| Typing lessons and progression | None | Not audited; not implemented | None |
| Typing games and mechanics | None | Not audited; not implemented | None |
| Personal statistics and charts | None | Not audited; not implemented | None |
| Test history and persistence | None | Not audited; not implemented | None |
| Leaderboard | None | Not audited; not implemented | None |
| Keyboard guide | None | Not audited; not implemented | None |
| Settings and preference persistence | None | Not audited; not implemented | None |
| About, FAQ, privacy, terms | None | Not audited; not implemented | None |
| Light and dark themes | TypeFlow palette and in-app theme toggle | Partial; website behavior not audited | Web and Linux release builds succeeded |
| Brand assets, fonts, icons, and animations | Prompt color tokens and a native keyboard mark | Partial; source logo/fonts/motion not audited | Not run |
| Responsive layouts and navigation | Responsive test layout; feature routes absent | Partial; website routes not audited | Not run |
| CSV, JSON, PDF, sharing, printing | None | Not audited; not implemented | None |

No row can be marked complete until the source website is accessible and the
Flutter behavior has been checked against it. The first implementation increment
uses only the conversion brief; it does not establish full website parity.
