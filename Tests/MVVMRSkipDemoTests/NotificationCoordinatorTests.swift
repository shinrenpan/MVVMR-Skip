import Foundation
import Testing
@testable import MVVMRSkipDemo

@MainActor
struct NotificationCoordinatorTests {

  @Test
  func `settings deeplink payload parses to settings route`() {
    let route = NotificationCoordinator.route(from: ["deeplink": "mvvmr://settings"])
    #expect(route == .settings)
  }

  @Test
  func `posts deeplink payload parses to postDetail`() {
    let route = NotificationCoordinator.route(from: ["deeplink": "mvvmr://posts/1"])
    #expect(route == .postDetail(id: 1, title: "Post #1", body: ""))
  }

  @Test
  func `missing deeplink key returns nil`() {
    #expect(NotificationCoordinator.route(from: ["other": "x"]) == nil)
  }

  @Test
  func `wrong scheme in payload returns nil`() {
    #expect(NotificationCoordinator.route(from: ["deeplink": "https://posts/1"]) == nil)
  }
}
