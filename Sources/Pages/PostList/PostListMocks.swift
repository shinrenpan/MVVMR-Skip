#if DEBUG
extension PostListViewModel.Post {
  static let mock: Self = .init(id: 1, userId: 1, title: "Understanding MVVMR", body: "MVVMR replaces the UIKit C layer with a pure-SwiftUI Router.")
  static let mocks: [Self] = [
    .init(id: 1, userId: 1, title: "Understanding MVVMR", body: "MVVMR replaces the UIKit C layer with a pure-SwiftUI Router, keeping M/VM/V untouched."),
    .init(id: 2, userId: 1, title: "SwiftUI Router", body: "NavigationStack and sheet(item:) replace UINavigationController and present(_:)."),
    .init(id: 3, userId: 2, title: "@Observable ViewModel", body: "Swift's Observation framework provides automatic fine-grained tracking — no @Published needed."),
    .init(id: 4, userId: 2, title: "doAction Single Entry Point", body: "All state changes flow through one async function. Predictable, traceable, and easy to test."),
    .init(id: 5, userId: 3, title: "onRoute for Navigation", body: "The ViewModel signals intent via onRoute. The Router View decides how to navigate."),
  ]
}
#endif
