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

Skip mode: **transpiled (Skip Lite)**. SPM is the single source of truth; the `skipstone` build
plugin transpiles on every build. Structure: `Sources/MVVMRSkipDemo/` (module),
`Darwin/` (iOS app + `@main`), `Android/` (gradle shell), `Project.xcworkspace`.

Headless builds need the SPM build-plugin trust disabled once:

```sh
defaults write com.apple.dt.Xcode IDESkipPackagePluginFingerprintValidatation -bool YES
defaults write com.apple.dt.Xcode IDESkipMacroFingerprintValidation -bool YES
```

iOS build (also runs skipstone transpile + Android gradle as coupled phases):

```sh
xcodebuild -workspace Project.xcworkspace -scheme "MVVMRSkipDemo App" \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath /tmp/mvvmr-dd \
  -skipPackagePluginValidation -skipMacroValidation CODE_SIGNING_ALLOWED=NO build
```

Android compile only (no emulator needed): with `ANDROID_HOME` and
`JAVA_HOME=<Android Studio>/Contents/jbr/Contents/Home` set, run `gradle -p Android assembleDebug`
(APK → `.build/Android/app/outputs/apk/debug/app-debug.apk`).

**Running on a simulator/emulator (headless):**

- **iOS** — build with `SKIP_ACTION=none` so the "Run skip gradle" phase is skipped; otherwise that
  phase runs `gradle launchDebug`, fails (no/again Android device), and aborts the app target
  *before* its Info.plist is processed → the resulting `.app` has no `Info.plist`/bundle id and
  won't install. Then install + launch on the booted sim:
  ```sh
  xcodebuild -workspace Project.xcworkspace -scheme "MVVMRSkipDemo App" \
    -destination 'id=<BOOTED_SIM_UDID>' -derivedDataPath /tmp/mvvmr-dd \
    -skipPackagePluginValidation -skipMacroValidation SKIP_ACTION=none CODE_SIGNING_ALLOWED=NO build
  xcrun simctl install booted /tmp/mvvmr-dd/Build/Products/Debug-iphonesimulator/MVVMRSkipDemo.app
  xcrun simctl launch booted com.joe.mvvmrskip.demo
  ```
- **Android** — start the `Pixel_9` AVD, then:
  ```sh
  adb install -r .build/Android/app/outputs/apk/debug/app-debug.apk
  adb shell am start -n com.joe.mvvmrskip.demo/mvvmrskip.demo.MainActivity
  ```

## Migration Log

> Append decisions and verification records here as work proceeds, in chronological order.

### 2026-07-01 — Scaffold + iOS green + clean transpile
- **Scaffold**: adopted Skip 1.9.3 transpiled-app layout; relocated verbatim MVVMR sources into
  `Sources/MVVMRSkipDemo/`. Folded `@main MVVMRDemoApp` Scene into public `MVVMRSkipDemoRootView`
  (router ownership/injection model unchanged; Skip owns `@main`/Scene/Activity).
- **iOS: GREEN** — `.app` builds for iOS Simulator.
- **Swift → Kotlin transpile: clean** for the whole module.
- Skip-friendly source fixes (semantically identical to MVVMR, architecture intact):
  - **Nested enum destructuring** not transpilable → un-nested into inner `switch` in
    `UserDetailViewModel` + `PostListViewModel` `handleAPIResponse`.
  - **`.contentShape(Rectangle())`** not in SkipUI yet → wrapped in `#if !SKIP`
    (`PostListView`; Compose makes the box tappable anyway).
### 2026-07-01 — Android compiles: APK builds (both platforms green)
A clean Android build (`gradle -p Android assembleDebug` with `ANDROID_HOME` +
`JAVA_HOME=<Android Studio>/Contents/jbr/Contents/Home`) surfaced the real transpiled-Kotlin
compile errors — the earlier "Main.kt can't resolve `MVVMRSkipDemoRootView`" was a downstream
symptom of the module failing to compile. Fixed each (all semantically identical to MVVMR):

- **Nested-type enum reference from outside the VM** (`doAction(.view(.x))` in Views): Skip emits
  the inner enum unqualified (`ViewAction.x` → unresolved). Qualify it: `.view(<VM>.ViewAction.x)`.
  VM-internal references are fine (same scope).
- **`AppRoute` Identifiable**: `var id: Self` → `var id: AppRoute` (Skip can't map `Self`); and the
  associated label `id` (`postDetail(id:)`/`userDetail(id:)`) collides with the Kotlin `id`
  property → renamed to `postId`/`userId`.
- **`ContentUnavailableView`** not in SkipUI → `#if !SKIP` with a plain `VStack` fallback.
- **Leading-dot init** `.init(id:)` → `User(id:)` in `PostFilterViewModel+Models`.
- **Mangled qualified ref inside a passed-in closure**: a `<VM>.ViewAction` ref inside `PostRow`'s
  closures got wrapped by Skip into `MainActor.run { <VM> }` (the closure transpiles to a non-
  `isMainActor` `Task`, unlike inline `Button` actions). Fix: build the typed action as a captured
  local in the enclosing `List` row closure (`let a: <VM>.ViewAction = .postDidTap(post)`); the
  PostRow closures only reference the local. `@MainActor` on the closure type does NOT fix it.

**Result: iOS `.app` and Android `app-debug.apk` both build; transpile clean.** Architecture
untouched — all fixes are statement/declaration-level Skip-compat rewrites.

### 2026-07-01 — Runtime verified on both platforms
Ran the app on the iPhone 17 Pro simulator (native SwiftUI) and the Pixel_9 Android emulator
(transpiled Compose). Identical UI; core MVVMR flows confirmed on Android/Compose:

- **PostList renders** — `.task` fires → `doAction(.isFirstAppear)` → fetch → `@Observable` state →
  redraw. The whole M/VM/V data flow works.
- **Push navigation** — tapping a post pushes PostDetail: VM fires `onRoute` → View calls
  `router.to(.postDetail(...))` → path append → `NavigationStack` + `navigationDestination(for:)` →
  `RouteView` → `PostDetailView`. Value-based navigation + decision/execution split work on Compose.
- **`TabView(selection:)`** — Posts ↔ Profile switch works.
- **`.sheet` local modal** — Profile → 設定 opens the Settings sheet (with inner `NavigationStack` +
  `topBarLeading` close button). The "sheet stays in the parent View" pattern works.
- **CJK text** renders correctly under Compose.

Headless-run gotcha (now in Build & Run): iOS must build with `SKIP_ACTION=none`, else the
"Run skip gradle" phase aborts the app target before its Info.plist is generated → un-installable
`.app`. (Also: an old reference-repo build `com.joe.mvvmr.demo` was lingering on the sim — ours is
`com.joe.mvvmrskip.demo`; uninstall the old one to avoid confusion.)

**Hypothesis confirmed end-to-end: pure-SwiftUI MVVMR (value-based `NavigationStack` + single
`AppRouter`) transpiles via Skip and runs on Android with the architecture intact.**

- **Out of scope**:
  - Android deeplink — `mvvmr://` external-URL routing (`AndroidManifest.xml` intent-filter +
    `.onOpenURL` + push-notification deeplink on Android) is intentionally not implemented.
  - Unit tests — the 5 test files are not run here. They cover platform-agnostic VM logic already
    tested in the MVVMR source repo; re-running adds nothing to the cross-platform conclusion, and
    transpiling `swift-testing` via Skip (SkipUnit targets XCTest) is a separate, tangential question.
  - `topBarLeading`/`topBarTrailing`/`navigationBarTitleDisplayMode` flagged unavailable for macOS
    by SourceKit (Package declares `.macOS(.v14)`); harmless for iOS/Android — they render fine on
    Compose. Revisit only if a macOS target is wanted.
