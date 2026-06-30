import SwiftUI

struct UserDetailView: View {
  // 自己 @State 持有 VM（由 userId 組裝），.task 觸發 fetch。
  @State private var viewModel: UserDetailViewModel

  init(userId: Int) {
    self._viewModel = State(initialValue: UserDetailViewModel(userId: userId))
  }

  var body: some View {
    Group {
      switch viewModel.state.api.fetchUser {
      case let .error(message):
        #if !SKIP
        ContentUnavailableView(message, systemImage: "exclamationmark.triangle")
        #else
        // ContentUnavailableView isn't in SkipUI yet; plain fallback for Android.
        VStack(spacing: 8) {
          Image(systemName: "exclamationmark.triangle")
          Text(message)
        }
        #endif
      default:
        if let user = viewModel.state.user {
          UserInfoView(user: user)
        } else {
          ProgressView()
        }
      }
    }
    .navigationTitle(viewModel.state.user?.name ?? "User \(viewModel.userId)")
    .navigationBarTitleDisplayMode(.inline)
    .task {
      await viewModel.doAction(.view(UserDetailViewModel.ViewAction.isFirstAppear))
    }
  }
}

// MARK: - Subviews

private extension UserDetailView {
  struct UserInfoView: View {
    let user: UserDetailViewModel.User

    var body: some View {
      List {
        Section {
          LabeledContent("Name", value: user.name)
          LabeledContent("Email", value: user.email)
          LabeledContent("Company", value: user.company)
        }
      }
    }
  }
}

#if DEBUG
#Preview {
  NavigationStack {
    UserDetailView(userId: 1)
  }
}
#endif
