import SwiftUI

struct ProfileView: View {
  @Environment(AppRouter.self) private var router
  @Environment(\.openURL) private var openURL
  @State private var viewModel = ProfileViewModel()
  @State private var showingSettings = false        // local modal — 留在 View（局部）

  var body: some View {
    List {
      Section("App") {
        LabeledContent("版本", value: "1.0.0")
      }
      Section {
        Button("前往文章列表") {
          Task { await viewModel.doAction(.view(ProfileViewModel.ViewAction.toPosts)) }
        }
        Button("設定") {
          Task { await viewModel.doAction(.view(ProfileViewModel.ViewAction.toSettings)) }
        }
      }
      Section("Deeplink Demo") {
        Button("mvvmr://settings") {
          Task { await viewModel.doAction(.view(ProfileViewModel.ViewAction.triggerDeeplink(URL(string: "mvvmr://settings")!))) }
        }
        Button("mvvmr://posts/1") {
          Task { await viewModel.doAction(.view(ProfileViewModel.ViewAction.triggerDeeplink(URL(string: "mvvmr://posts/1")!))) }
        }
      }
      Section("Push Notification Demo") {
        Button("5 秒後推播 → mvvmr://settings") {
          Task { await viewModel.doAction(.view(ProfileViewModel.ViewAction.scheduleNotification(deeplinkURL: "mvvmr://settings"))) }
        }
        Button("5 秒後推播 → mvvmr://posts/1") {
          Task { await viewModel.doAction(.view(ProfileViewModel.ViewAction.scheduleNotification(deeplinkURL: "mvvmr://posts/1"))) }
        }
      }
    }
    .navigationTitle("Profile")
    .sheet(isPresented: $showingSettings) {
      NavigationStack {
        SettingsView()
      }
    }
    .onAppear {
      viewModel.onRoute = { route in
        switch route {
        case .toPosts:
          router.switchTab(.posts)
        case .toSettings:
          showingSettings = true
        case let .openDeeplinkURL(url):
          openURL(url)
        }
      }
    }
  }
}

#if DEBUG
#Preview {
  NavigationStack {
    ProfileView()
  }
  .environment(AppRouter())
}
#endif
