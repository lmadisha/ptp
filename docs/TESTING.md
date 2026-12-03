# Testing

Three layers of testing:
- **Unit tests** for logic.
- **Trace replay** for detection.
- **Field drills** for the real world.

## 1. Unit tests (`PTPCore`)
- Run: `swift test --package-path Packages/PTPCore`
- Cover every state-machine transition in [ARCHITECTURE.md](ARCHITECTURE.md), with its timing.
- Use an injected clock. Never call `Date()` or sleep in tests.

## 1a. Tip jar (`PTPAppTests`)
`TipJarTests` loads the three tips from `PTPApp/Tips.storekit` with `SKTestSession`, buys the smallest and checks the thank-you. Run it with ⌘U in Xcode (PTPApp scheme). From the command line (`xcodebuild test -scheme PTPApp -only-testing:PTPAppTests`) it is skipped: on iOS 26 Simulators the CLI does not sync the `.storekit` file (Apple feedback FB22237318), so StoreKit returns no products.

## 2. Trace replay
Recorded distance logs from real devices live in `Packages/PTPCore/Tests/Fixtures/`. Each trace is a CSV with these columns: `t_ms, distance_m, source, app_state, battery_pct, rssi_dbm`.

Each trace has an expected outcome:

| Trace | Expected |
|---|---|
| `table-walk-away.csv` | Warning, then Alarm |
| `snatch-run.csv` | Alarm within 5 s of separation |
| `pocket-crowd.csv` | No Alarm (at most one Warning) |
| `airplane-mode.csv` | Alarm 3 s after the last signal (the app notices it up to one `tickInterval`, 0.5 s, later) |
| `bag-noise.csv` | No Alarm |

**Adding a trace** (from a Gate 1 drill, say):
1. Cut the drill out of the raw watch log. `--start` is when the watch was armed, `--mark` the separation from the results sheet:
   `scripts/cut_trace.py ptp-watch-….diagnostics.csv --start 14:02:10 --end 14:02:55 --mark 14:02:31 -o Packages/PTPCore/Tests/Fixtures/table-walk-away.csv`
   For a signal-loss drill, end at the last reading before the silence. The fixture keeps the six columns, with time counted from arming; the raw log stays out of the repo.
2. Add its expectation to `traces` in `Packages/PTPCore/Tests/PTPCoreTests/TraceReplayTests.swift`, using the separation offset the script printed. A fixture without one fails the suite.
3. Run `swift test --package-path Packages/PTPCore`. The replay prints a table (expected, result, first Warning, first Alarm) for the PR.

The replay drives the state machine as the watch does: arm at 0, each row as a sample, a tick every `tickInterval`. It doesn't model a suspended app.

**Rules:**
- Any change to `DetectionConfig` must keep all traces passing.
- A new false alarm found in beta becomes a new trace.

## 3. Field drills
Run these before each phase gate, on at least two watch models:

| Drill | Repeats | Pass |
|---|---|---|
| Walk away from the phone on a table | 10 | Alert in under 5 s |
| Helper grabs the phone and walks off fast | 10 | Alert in under 5 s |
| Airplane mode switched on while armed | 10 | Alarm 10/10 |
| Alarm → Mark as Lost screen | 10 | Under 15 s |
| 4 h armed, normal use | 2 | Under 15% watch battery |
| Club or crowd simulation, phone in pocket | 3 sessions | No false alarm |

For Gate 0, see [GATE0_RUNBOOK.md](GATE0_RUNBOOK.md) (closed 2026-12-03). For Gate 1, follow [GATE1_RUNBOOK.md](GATE1_RUNBOOK.md): it has the exact drills, the 4-hour sessions and the trace recordings. For Gate 2 and the Phase 2 task drills, follow [GATE2_RUNBOOK.md](GATE2_RUNBOOK.md).

Log each drill in `docs/drills/YYYY-MM-DD.md`: device models, OS versions, results, notes.

## Safety during drills
Only drill with your own phone or a helper's, with their agreement. Never stage a "theft" in public where bystanders could react.
