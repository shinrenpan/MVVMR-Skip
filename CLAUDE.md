# MVVMR-Skip

Bring **MVVMR** cross-platform via **Skip**, **without breaking the MVVMR architecture**.

- **MVVMR is the source of truth**: `/Users/joe/Documents/github/MVVMR` (read its `CLAUDE.md`).
  This repo does not redefine the architecture — it only adds the Skip cross-platform layer.

## Goal

Take MVVMR (MVVMC implemented in Pure SwiftUI: `FeatureView` holds its own `@State` view model,
navigation on `NavigationStack` + a single `@Environment` `AppRouter`, routes as values) and make it
run on Android through Skip — while the MVVMR architecture stays intact.

The core promise:

> **"Architecture zero-break"** ≠ "not a single line changed". The M / VM / V relationships, the
> `doAction` single entry point, the `onRoute` / `onCallback` intent discipline, and the
> single-`AppRouter` navigation model all stay intact. Scaffolding-layer minimal edits are allowed
> (e.g. `public` for cross-module access, `nonisolated(unsafe)` on global type properties,
> `#if !SKIP` wrapping of platform-only code).

## MVVMR invariants (must not break)

From the MVVMR source of truth — verify these still hold after every Skip change:

- **Decision vs execution split**: VM fires `onRoute`/`onCallback` *intent*; the View executes via
  `router.to(...)`. VM never imports/touches `AppRoute` or `AppRouter`.
- **M & VM verbatim**, single `doAction` entry, `Action` enum unchanged.
- **No per-feature Router** — the only "R" is the single `@Observable @MainActor` `AppRouter`,
  injected via `@Environment` (not a singleton).
- **Global navigation vs local modal**: push / back / tab / deeplink-cover go through `AppRouter`;
  a callback-bearing local modal (PostFilter, Settings) is a `.sheet` that stays in its parent
  `FeatureView` (`@State showingXxx` + `onCallback`).
- **`back()` is programmatic-only** (no `from:`), covers nav-path + deeplink-cover, not local sheets.
- **V caveat**: `NavigationStack` does not guarantee the root is realized — every state branch must
  return a concrete view or `.task`/`.onAppear` never fires. Watch this closely under Compose.

## Skip layer

Skip (skip.tools) transpiles Swift → Kotlin/Compose. SPM is the single source of truth.

What Skip has to carry across — the Pure-SwiftUI navigation surface MVVMR relies on (verify each on
Android, none assumed working):

- `NavigationStack` + `navigationDestination(for: AppRoute.self)`
- `@Environment(AppRouter.self)` (an `@Observable` delivered through `@Environment`)
- value-based routes (`AppRoute: Hashable`), `RouteView` mapping route → screen
- `TabView(selection:)`, `.fullScreenCover(item:)`, `.sheet(isPresented:/item:)`
- `.onOpenURL` deeplink and `UserNotifications`

Known Skip constraints to keep in mind (general Skip behavior, confirm as they come up):

- Type inference is weaker than swiftc — declare explicit types where nested leading-dot enums or
  inference fail; rewrite `case where` as an inner `switch`.
- Kotlin uses GC, not ARC — cross-closure `[weak]` capture can release early; use strong references
  in the Android branch when needed.

## Conventions

- Module / product name: **`MVVMRSkipDemo`** (mirrors `MVVMRDemo`). Keep SPM module name, folder
  name, `Skip.env` `PRODUCT_NAME`, and `@testable import` aligned.
- iOS 17+ (relies on `@Observable`).
- Testing: inject results directly via `doAction(.apiResponse(...))` — no protocols, no mocks.

## Build & Run

> TBD — repo is currently empty. Fill in as the iOS target, Skip wiring, and Android shell land.

## Migration Log

> Append decisions and verification records here as work proceeds, in chronological order.

- _(empty — project not yet scaffolded)_
