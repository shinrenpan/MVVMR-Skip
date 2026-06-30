import SwiftUI

struct RootView: View {
  @Environment(AppRouter.self) private var router

  var body: some View {
    @Bindable var router = router

    TabView(selection: $router.tab) {
      NavigationStack(path: $router.postsPath) {
        PostListView()
          .navigationDestination(for: AppRoute.self) { route in
            RouteView(route: route)
          }
      }
      .tabItem { Label("Posts", systemImage: "list.bullet") }
      .tag(AppTab.posts)

      NavigationStack(path: $router.profilePath) {
        ProfileView()
          .navigationDestination(for: AppRoute.self) { route in
            RouteView(route: route)
          }
      }
      .tabItem { Label("Profile", systemImage: "person") }
      .tag(AppTab.profile)
    }
    .fullScreenCover(item: $router.deeplinkRoute) { route in
      NavigationStack {
        RouteView(route: route)
          .toolbar {
            ToolbarItem(placement: .topBarLeading) {
              Button("Close") { router.back() }
            }
          }
      }
    }
    .onOpenURL { url in
      guard let route = AppRoute(url: url) else { return }
      router.deeplink(route)
    }
  }
}
