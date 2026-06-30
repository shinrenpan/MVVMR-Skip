import Foundation

// MARK: - AppTab

enum AppTab: Hashable, Sendable {
  case posts
  case profile
}

// MARK: - AppRoute

enum AppRoute: Hashable, Sendable {
  case postDetail(id: Int, title: String, body: String)
  case userDetail(id: Int)
  case settings
}

// MARK: - Identifiable (for .sheet(item:))

extension AppRoute: Identifiable {
  var id: Self { self }
}

// MARK: - URL parsing (deeplink)

extension AppRoute {
  init?(url: URL) {
    guard url.scheme == "mvvmr" else { return nil }
    switch url.host {
    case "settings":
      self = .settings
    case "posts":
      guard let idString = url.pathComponents.dropFirst().first,
            let id = Int(idString) else { return nil }
      self = .postDetail(id: id, title: "Post #\(id)", body: "")
    default:
      return nil
    }
  }
}
