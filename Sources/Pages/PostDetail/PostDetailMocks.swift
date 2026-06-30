#if DEBUG
extension PostDetailViewModel.Post {
  static let mock: Self = .init(
    id: 1,
    title: "Understanding MVVMR",
    body: "MVVMR replaces the UIKit C layer with a pure-SwiftUI Router, keeping M/VM/V untouched."
  )
}
#endif
