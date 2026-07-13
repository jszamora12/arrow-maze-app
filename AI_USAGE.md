# AI Usage — Arrow Maze App (Flutter)

> **Compliance statement (course policy, Section 7).** This project was built
> with AI assistance. In line with Section 7.1, **the team is responsible for
> all delivered code** and can explain, justify and modify any fragment of it.
> Every architectural, design and mechanic decision was **made by the team**;
> the AI acted as an implementer and reviewer against those decisions, never as
> the decision-maker (Section 7.3, item 15 — "avoid blind dependency").

---

## 1. Tools used

| Tool | Version / model | Role in the workflow |
|---|---|---|
| Claude (Anthropic) | Model family evolved with the project: **Sonnet 4.6** in the early phases (Jun 2026); **Opus 4.8 / Sonnet 5 / Fable 5** in later phases (Jul 2026) | Pair-programming partner: domain modelling, use cases, tests, refactors, UI, documentation |
| Claude Code | CLI agent (Anthropic) | Ran the analyze/test/build loop, edited files in-repo, and produced the Conventional-Commit history |

The AI was driven from a persistent project brief (`CLAUDE.md`) that fixed the
stack, the four-layer Clean Mobile Architecture (Efthymiou), the GoF pattern
catalogue and the test naming convention **before** any code was requested.

---

## 2. Model-selection strategy (our prompt/model engineering)

To use AI *professionally* rather than blindly (Section 7.3, items 11 and 15),
the team followed an explicit **model-per-task policy**. The principle: match the
model to the cognitive weight of the task, so that ambiguous or architectural
work gets the strongest model and mechanical work gets the cheapest one.

| Task type | Model tier | Effort | Why |
|---|---|---|---|
| Architectural decisions, resolving design ambiguity, non-obvious debugging | **Opus** | High–Max | Genuine trade-offs or multiple valid options; needs exploration |
| Domain/use-case/data code from a clear spec, test suites, scoped refactors | **Sonnet** (default) | Medium–High | Design already decided; AI implements and validates against it |
| Documentation, README/markdown, DTOs/mappers boilerplate, mechanical renames | **Haiku** | Low | Textual or mechanical work with no domain reasoning |

This policy is what let us catch AI mistakes early: the strongest model was
reserved for exactly the decisions where a wrong call is expensive (see §5).

---

## 3. Per-task log

The **Conventional-Commit history is the granular, auditable record** of what was
AI-assisted and what the team changed afterwards (Section 7.3, item 14 — granular
version control). The table below groups that history by concern.

| Task | Model tier | Prompt (faithful paraphrase) | Result | Team modification / verification |
|---|---|---|---|---|
| Project setup (Phase 0) | Sonnet | "Scaffold a Flutter project with a Clean Architecture folder layout and a CI workflow" | `lib/` four-layer skeleton, `.github/workflows/ci.yml`, `.gitignore` | Reviewed layer boundaries against Efthymiou before writing any logic |
| Domain layer (Phase 1) | Sonnet · Medium | "Model the board as a Composite over a directed graph; entities, value objects, domain services, ports, and the GoF patterns from the brief" | 24 domain classes + 106 AAA unit tests | Corrected the scoring criteria and the aggregate invariants; translated all comments to Spanish by hand |
| Use cases + Command/Template Method (Phase 4) | Sonnet · Medium | "`BaseUseCase<I,O>` as a Template Method; use cases depending only on domain ports; wrap actions in a Command" | 6 use cases, `Command`, `BaseUseCase`, 12 tests | Verified use cases depend on ports, not implementations (DIP) |
| AOP decorators (Phase 5) | Sonnet | "`UseCase<I,O>` interface + Logging / ExceptionHandling / Authorized decorators, **no AOP library**, stacked in the DI container" | 3 decorators + `ISessionProvider` + `AppException` hierarchy + tests | Verified the decorator stack composes in the right order in `injection_container.dart` |
| Offline-first data layer (Phase 8) | Sonnet · Medium | "Repositories implementing the domain ports; Dio gateways + Hive DAOs behind Adapter/Facade; wire with get_it" | Repos, DAOs, mappers, `ApiClient` adapter, composition root + tests | Confirmed offline fallback with a dead-port test |
| Flutter MVVM UI (Phase 9) | Sonnet / Haiku | "Riverpod MVVM ViewModels, 7 screens, AudioManager Singleton, GameServiceFacade, ES/EN i18n, 15 JSON levels" | ViewModels, screens, audio, i18n, 15 solvable levels | Verified navigation and BFS-solvability of every level via tests |
| **Mechanic redesign** (critical) | **Opus** | "The real Arrow Maze is **tap-to-clear tangled arrows**, not rotate-and-walk. Redesign the domain accordingly" | New `Arrow` entity, `ArrowFiringService`, move budget, 15 regenerated levels | **The team caught the wrong mechanic while playtesting on device** — the whole domain was redesigned (see §5) |
| Cache versioning fix | Sonnet · Medium | "Old-format cached levels crash loading after the redesign — invalidate stale caches" | `formatVersion` catalog versioning in Hive | Reproduced the crash on device, then verified the fix |
| UI/UX polish | Haiku / Sonnet | "Design tokens, neon journey-map level select, material motion, caterpillar arrow flights, replay, split sfx/music channels" | `app_tokens.dart`, animated screens, audio pools | Tuned sound, haptics and timing on device through tokens |
| iOS/macOS networking | Sonnet · Medium | "Allow local HTTP in Info.plist and add macOS network client entitlements so the app reaches the local NestJS server" | `NSAppTransportSecurity` + macOS entitlements | Verified a live connection to the local backend |
| Leaderboard usernames | Sonnet | "Map and display real usernames, moves and time in the Leaderboard UI" | Extended `ScoreData`/mappers to carry username/moves/time | Verified the username shows on the live leaderboard |
| Offline progress sync (Supabase) | Sonnet · Medium | "On successful login, upload offline scores to the backend" | `SyncProgressUseCase` + `PlayerRemoteGateway`, executed from `SettingsViewModel` after auth | Verified offline highscores synchronise to Supabase after login |

---

## 4. Industry best practices we followed (Section 7.3)

- **Effective prompt engineering (11).** Prompts carried the architectural
  constraints explicitly (layer, pattern, "no AOP library", port not
  implementation). The `CLAUDE.md` brief was the shared, reusable context.
- **Critical review of output (12).** No generated code was accepted unreviewed;
  we checked it against SOLID, the GoF catalogue and the Dependency Rule.
- **Tests for generated code (13).** Every non-trivial algorithm is covered by a
  team-reviewed test (185 tests total, green). Tests are the verification
  mechanism, not the AI's word.
- **Granular version control (14).** Conventional Commits make each AI-assisted
  change and each human correction traceable.
- **Avoid blind dependency (15).** Architecture, patterns and the game mechanic
  were team decisions; the redesign (§5) is the clearest proof.
- **Protecting sensitive data (16).** No credentials, API keys or user data were
  ever placed in prompts; secrets live in `.env`/`--dart-define`, out of source.
- **Citation of generated work (17).** Non-obvious generated logic is explained
  in code comments and in this document.

---

## 5. Critical evaluation

- **Approximate AI-assisted code:** ~90%. All of it was reviewed, tested and,
  where necessary, corrected by the team.

- **Cases where the AI was wrong or sub-optimal, and how we caught them:**
  - **Wrong game mechanic (the big one).** The AI first implemented
    rotate-arrows-and-walk-a-character-to-an-exit. We discovered this by running
    the app **on device** and comparing it to the reference game on Google Play;
    the entire domain was then redesigned to *tap-to-clear tangled arrows*. This
    is our strongest example of item 15 — treating the AI as an implementer, not
    the source of truth.
  - **Silent audio bug.** `blocked.mp3` never played; the defect survived until
    on-device testing. The fix was preloaded per-effect audio pools, not the
    mapping we first suspected.
  - **Stale-cache crash.** Levels cached in the old format crashed loading after
    the redesign; we added catalog versioning (`formatVersion`) to invalidate
    them on existing devices.
  - **Package-API drift.** Minor mismatches (Riverpod 3 moved
    `ChangeNotifierProvider` to `legacy.dart`; `ref.listen` has no
    `fireImmediately`) were fixed against the installed package source rather
    than worked around.

- **Reflection.** AI dramatically accelerated boilerplate, tests and refactors,
  and was strongest when the team supplied clear architectural constraints. Its
  main risk was confidently building the *wrong thing* — the mechanic — which no
  amount of clean code would have saved. The mitigation was cheap and repeatable:
  frequent on-device verification, a test suite the team owns, and reserving the
  strongest model for genuinely ambiguous decisions.

---

## 6. How to verify these claims

- `git log --oneline` — the full Conventional-Commit trail behind every row of §3.
- `flutter test` — 185 tests, green.
- `flutter analyze` — clean.
- `CLAUDE.md` — the architectural brief the AI was constrained by.
