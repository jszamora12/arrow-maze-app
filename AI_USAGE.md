# AI Usage — Arrow Maze Game (Flutter)

This project was developed with AI assistance under the course policy
(Section 7). The team is responsible for **all** delivered code and can explain
any fragment of it.

## Tools

| Tool | Version / model | Role in the workflow |
|---|---|---|
| Claude (Anthropic) | Fable 5 / Opus 4.8 / Sonnet 5 | Pair-programming: implementation, tests, refactors, docs |
| Claude Code | CLI agent | Ran the build/test loop, edited files, committed |

Architecture, patterns, mechanics and design decisions were **decided by the
team**; the AI implemented and tested against those decisions.

## Per-task log

Commit history (Conventional Commits) is the granular record of what was
AI-assisted and what was hand-modified. Highlights:

| Task | Prompt (paraphrased) | Result | Team modifications / verification |
|---|---|---|---|
| Domain layer | "Model the board as a directed graph with Composite; entities, VOs, ports, GoF patterns" | Entities, value objects, services, ports + unit tests | Reviewed invariants; corrected scoring criteria |
| Use cases + AOP | "UseCase&lt;I,O&gt; interface, Logging/ExceptionHandling/Authorized decorators, no AOP libs" | Decorators + `ISessionProvider` + tests | Verified the decorator stack composes correctly |
| Data layer | "Offline-first repos implementing domain ports; Dio/Hive gateways, get_it" | Repos, DAOs, mappers, composition root + tests | Confirmed offline fallback with a dead-port test |
| **Mechanic redesign** | "The real game is tap-to-clear tangled arrows, not rotate-and-walk" | New `Arrow`/`ArrowFiringService`, budget, 15 levels regenerated | Team caught that the original mechanic was wrong while playtesting on device |
| UI/UX polish | "Design tokens, journey map, neon board, replay, audio channels, caterpillar animation" | Tokens, screens, animations, audio pools | Verified sound/haptics on device; tuned via tokens |
| iOS Network Config | "Update Info.plist to allow local HTTP connections" | Added NSAppTransportSecurity configuration in Info.plist | Verified connection success to the local NestJS server |
| macOS/iOS Network & Leaderboard | "Fix macOS network client connection, map and show usernames in Leaderboard UI" | Added network entitlements in macOS; updated Score and mapping to include username, moves, and time | Verified connection success and username display in Leaderboard |


## Critical evaluation

- **Approximate AI-assisted code:** ~90%. All of it was reviewed, tested and,
  where needed, corrected by the team.
- **Cases where the AI was wrong or sub-optimal, and how we caught them:**
  - It first implemented the **wrong game mechanic** (rotate arrows and walk a
    character to an exit). We discovered this by running the app on device and
    comparing to the reference game; the whole domain was then redesigned to
    tap-to-clear.
  - A **silent audio bug** (`blocked.mp3` never played) survived until on-device
    testing; the fix was preloaded per-effect audio pools, not the mapping.
  - Cached levels in the old format **crashed level loading** after the
    redesign; we added catalog versioning to invalidate stale caches.
  - Minor lint/API mismatches (Riverpod 3 `ChangeNotifierProvider` moved to
    `legacy.dart`, `ref.listen` has no `fireImmediately`) were fixed against the
    installed package source.
- **Reflection:** AI dramatically accelerated boilerplate, tests and refactors,
  and was strongest when the team supplied clear architectural constraints.
  Its main risk was confidently building the *wrong thing* (the mechanic);
  the mitigation was frequent on-device verification and treating the AI as an
  implementer, not the decision-maker. Every non-trivial algorithm is covered
  by team-reviewed tests as the verification mechanism.
