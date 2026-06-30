import Foundation
import Testing
@testable import MVVMRSkipDemo

@MainActor
struct AppRouteTests {

  // MARK: - 合法 deeplink

  @Test
  func `settings url parses to settings route`() {
    let route = AppRoute(url: URL(string: "mvvmr://settings")!)
    #expect(route == .settings)
  }

  @Test
  func `posts url with numeric id parses to postDetail`() {
    let route = AppRoute(url: URL(string: "mvvmr://posts/1")!)
    #expect(route == .postDetail(id: 1, title: "Post #1", body: ""))
  }

  // MARK: - 不合法 deeplink → nil

  @Test
  func `wrong scheme returns nil`() {
    #expect(AppRoute(url: URL(string: "https://posts/1")!) == nil)
  }

  @Test
  func `posts without id returns nil`() {
    #expect(AppRoute(url: URL(string: "mvvmr://posts")!) == nil)
  }

  @Test
  func `posts with non-numeric id returns nil`() {
    #expect(AppRoute(url: URL(string: "mvvmr://posts/abc")!) == nil)
  }

  @Test
  func `unknown host returns nil`() {
    #expect(AppRoute(url: URL(string: "mvvmr://unknown")!) == nil)
  }
}
