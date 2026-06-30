(繁體中文｜[English](./README.en.md))

# MVVMR-Skip

> **MVVMR** + [Skip.tools](https://skip.tools)：把純 SwiftUI 的 MVVMR 架構帶到 Android,**架構零破壞**。

[MVVMR](https://github.com/shinrenpan/MVVMR) 是 MVVMC 的純 SwiftUI 實作（把 UIKit 的 C 層換成值型 `NavigationStack` + 單一 `AppRouter`）。MVVMR-Skip 不重寫架構、不重做導航,只在轉譯/編譯卡關處做語義等價的最小調整,讓同一份 M / VM / V / Router 程式碼透過 Skip 轉譯,在 Android 上以 Compose 運行。

---

## 與 MVVMR 的關係

|              | MVVMR                              | MVVMR-Skip（本 repo）                       |
|---           |---                                 |---                                          |
| 導航層       | 純 SwiftUI（`NavigationStack` + `AppRouter`） | **完全相同**（無 per-platform 分叉）   |
| 跨平台手法   | (不跨平台)                         | Skip 轉譯 + 卡關處 `#if !SKIP` / 寫法調整   |
| iOS 行為     | 基準                               | **與基準一致**                              |
| 適用對象     | iOS-only 新專案                    | **既有 MVVMR 專案要加 Android**             |

> 核心訴求是「不破壞 MVVMR 架構」：M / VM / V 關係、`doAction` 單一進入點、`onRoute` / `onCallback` 意圖、單一 `AppRouter` 模型全部保留;改動僅止於鷹架層與 Skip 相容寫法。

---

## Baseline

| 項目 | 值 |
|---|---|
| 來源 | [shinrenpan/MVVMR](https://github.com/shinrenpan/MVVMR)（iOS-only 原版） |
| Skip 模式 | **Skip Lite**（Swift → Kotlin/Compose 轉譯） |
| 部署目標 | iOS 17+ / Android |

> 第一個 commit 即為 MVVMR 原始碼原貌（baseline）,後續 commit 為加上 Skip 支援所做的最小幅度改動;每個決策記錄在 `CLAUDE.md` 的 Migration Log。

---

## Repo 狀態

✅ **雙平台執行驗證完成**（2026-07-01）。iOS（原生 SwiftUI）與 Android（轉譯 Compose）跑同一份程式碼,UI 一致;PostList 載入、push 導航、TabView 切換、`.sheet` 本地 modal 皆於 Android 實機驗證通過。

詳細的 Skip 適配規則、每個問題與修法,記錄在 `CLAUDE.md` 的 Migration Log。

---

## 重點發現

- **沒有 C 層可分叉** —— MVVMR 本來就是純 SwiftUI,Skip 移植不需要像 UIKit-based 架構那樣把導航層寫兩份。
- **`@State` 持有 ViewModel 的雙向影響**（同 Skip 版本下,相對於 C 層持有 `@State`、View 拿 `let` 的做法）：
  - 在傳入子 View 的 closure 內,限定的巢狀 enum 參照會被轉譯包壞 → 需把 action 外提成 local。
  - 但 `.task` 觸發的資料載入在 Android 上能正常收斂。

---

## License

[MIT](./LICENSE)
