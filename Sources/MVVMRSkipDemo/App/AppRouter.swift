import Foundation
import Observation

@MainActor
@Observable
final class AppRouter {
  // 集中持有全域導航狀態（navigation as data：路由是值）
  var tab: AppTab = .posts
  var postsPath: [AppRoute] = []
  var profilePath: [AppRoute] = []
  var deeplinkRoute: AppRoute?            // 全螢幕 cover — 獨立 context

  // MARK: - 統一導航入口（對齊 MVVMC 的 to / back）

  func to(_ route: AppRoute) {
    switch tab {
    case .posts:   postsPath.append(route)
    case .profile: profilePath.append(route)
    }
  }

  /// 統一後退：cover 優先，否則 pop 當前 tab 的 path。
  func back() {
    if deeplinkRoute != nil {
      deeplinkRoute = nil
      return
    }
    switch tab {
    case .posts:   if !postsPath.isEmpty   { postsPath.removeLast() }
    case .profile: if !profilePath.isEmpty { profilePath.removeLast() }
    }
  }

  func backToRoot() {
    switch tab {
    case .posts:   postsPath.removeAll()
    case .profile: profilePath.removeAll()
    }
  }

  func switchTab(_ tab: AppTab) {
    self.tab = tab
  }

  func deeplink(_ route: AppRoute) {
    deeplinkRoute = route
  }
}
