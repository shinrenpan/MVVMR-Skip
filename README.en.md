([繁體中文](./README.md)｜English)

# MVVMR-Skip

> **MVVMR** + [Skip.tools](https://skip.tools): bring the pure-SwiftUI MVVMR architecture to Android with **zero architecture changes**.

[MVVMR](https://github.com/shinrenpan/MVVMR) is MVVMC implemented in pure SwiftUI (the UIKit C layer is replaced by value-based `NavigationStack` + a single `AppRouter`). MVVMR-Skip doesn't rewrite the architecture or rework navigation — it makes only semantically-identical, minimal adjustments where the transpile/compile gets stuck, so the same M / VM / V / Router code runs on Android as Compose via Skip.

---

## Relationship to MVVMR

|              | MVVMR                              | MVVMR-Skip (this repo)                      |
|---           |---                                 |---                                          |
| Navigation layer | pure SwiftUI (`NavigationStack` + `AppRouter`) | **identical** (no per-platform fork) |
| Cross-platform approach | (iOS only)              | Skip transpile + `#if !SKIP` / wording tweaks where stuck |
| iOS behaviour | baseline                          | **identical to baseline**                   |
| Target audience | new iOS-only project            | **existing MVVMR project adding Android**   |

> Core promise: the MVVMR architecture is not disturbed. The M / VM / V relationships, the `doAction` single entry point, the `onRoute` / `onCallback` intent, and the single-`AppRouter` model are all preserved; changes are limited to scaffolding and Skip-compatibility wording.

---

## Baseline

| Item | Value |
|---|---|
| Source | [shinrenpan/MVVMR](https://github.com/shinrenpan/MVVMR) (iOS-only original) |
| Skip mode | **Skip Lite** (Swift → Kotlin/Compose transpilation) |
| Deployment target | iOS 17+ / Android |

> The first commit is the MVVMR sources verbatim (baseline); subsequent commits introduce the minimum changes needed to enable Skip. Every decision is recorded in `CLAUDE.md`'s Migration Log.

---

## Repo status

✅ **Runtime verified on both platforms** (2026-07-01). iOS (native SwiftUI) and Android (transpiled Compose) run the same code with identical UI; PostList load, push navigation, TabView switch, and `.sheet` local modal are all confirmed on the Android emulator.

Detailed Skip adaptation rules and each problem + fix are recorded in `CLAUDE.md`'s Migration Log.

---

## Key findings

- **No C layer to fork** — MVVMR is already pure SwiftUI, so the Skip port doesn't need the dual navigation implementation a UIKit-based architecture requires.
- **Bidirectional effect of the View owning the ViewModel via `@State`** (same Skip version, vs. a C layer owning the `@State` and the View taking a `let`):
  - Inside a closure passed to a child View, a qualified nested-enum reference gets mangled by the transpiler → hoist the action into a local.
  - But `.task`-driven data loading converges correctly on Android.

---

## License

[MIT](./LICENSE)
