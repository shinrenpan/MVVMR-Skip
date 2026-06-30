import UserNotifications

/// 純 SwiftUI 的推播 response 處理 —— 取代 MVVMC `SceneDelegate` 裡的 `UNUserNotificationCenterDelegate`。
///
/// 關鍵：只依賴 **UserNotifications** framework，不碰 UIKit、也不需要 `@UIApplicationDelegateAdaptor` / AppDelegate。
/// 由 `MVVMRDemoApp` 在 `.task` 注入 `router`（`@Environment` 只到 View 樹，非 View 的 coordinator 得手動拿）。
final class NotificationCoordinator: NSObject, UNUserNotificationCenterDelegate {

  /// 由 App 在 `.task` 設定。
  var router: AppRouter?

  /// 從推播 payload 解析出 deeplink route（純邏輯，方便單元測試）。
  static func route(from userInfo: [AnyHashable: Any]) -> AppRoute? {
    guard let urlString = userInfo["deeplink"] as? String,
          let url = URL(string: urlString) else { return nil }
    return AppRoute(url: url)
  }

  /// 點擊推播 → 跳轉。
  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse
  ) async {
    guard let route = Self.route(from: response.notification.request.content.userInfo) else { return }
    await MainActor.run { [router] in router?.deeplink(route) }
  }

  /// 讓推播在 App 前景時也顯示（對應 MVVMC 的 `willPresent`）。
  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification
  ) async -> UNNotificationPresentationOptions {
    [.banner, .sound]
  }
}
