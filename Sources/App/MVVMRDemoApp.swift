import SwiftUI
import UserNotifications

@main
struct MVVMRDemoApp: App {
  // App 持有全域 router（注入 View 樹）與 notification coordinator（非 View）。
  @State private var router = AppRouter()
  @State private var notifications = NotificationCoordinator()

  var body: some Scene {
    WindowGroup {
      RootView()
        .environment(router)                     // 注入 View 樹
        .task {
          notifications.router = router          // 非 View 的 coordinator 手動拿 router
          UNUserNotificationCenter.current().delegate = notifications
        }
    }
  }
}
