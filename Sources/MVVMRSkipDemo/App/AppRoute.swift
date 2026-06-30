import Foundation

// MARK: - AppTab

enum AppTab: Hashable, Sendable {
  case posts
  case profile
}

// MARK: - AppRoute

enum AppRoute: Hashable, Sendable {
  // NOTE: associated labels avoid `id` — under Skip the label becomes a Kotlin property and
  // would collide with the Identifiable `id` below.
  case postDetail(postId: Int, title: String, body: String)
  case userDetail(userId: Int)
  case settings
}

// MARK: - Identifiable (for .sheet(item:))

extension AppRoute: Identifiable {
  // `Self` doesn't transpile here; use the concrete type.
  var id: AppRoute { self }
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
      self = .postDetail(postId: id, title: "Post #\(id)", body: "")
    default:
      return nil
    }
  }
}
