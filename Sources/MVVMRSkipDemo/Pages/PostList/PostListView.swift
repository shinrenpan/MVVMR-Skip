import SwiftUI

struct PostListView: View {
  @Environment(AppRouter.self) private var router
  @State private var viewModel: PostListViewModel
  @State private var showingFilter = false        // local modal — 留在 View（局部）

  init(viewModel: PostListViewModel? = nil) {
    self._viewModel = State(initialValue: viewModel ?? PostListViewModel())
  }

  var body: some View {
    Group {
      switch viewModel.state.api.fetchPosts {
      case .loading:
        if viewModel.state.posts.isEmpty {
          ProgressView()
        } else {
          postsList()
        }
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
        postsList()
      }
    }
    .navigationTitle(viewModel.state.filterUserId.map { "User \($0)'s Posts" } ?? "Posts")
    .toolbar {
      ToolbarItem(placement: .topBarLeading) {
        Button("Profile") {
          Task { await viewModel.doAction(.view(PostListViewModel.ViewAction.toProfile)) }
        }
      }
      ToolbarItem(placement: .topBarTrailing) {
        Button("Filter") {
          Task { await viewModel.doAction(.view(PostListViewModel.ViewAction.showFilter)) }
        }
      }
    }
    .sheet(isPresented: $showingFilter) {
      NavigationStack {
        PostFilterView { callback in          // onCallback 在父 View 解析（async）
          showingFilter = false
          switch callback {
          case let .didSelectUser(user):
            await viewModel.doAction(.view(PostListViewModel.ViewAction.didFilterUser(user.id)))
          case .showAll:
            await viewModel.doAction(.view(PostListViewModel.ViewAction.clearFilter))
          case .didCancel:
            break
          }
        }
      }
    }
    .onAppear {                                 // wire onRoute → router（≈ viewDidLoad）
      viewModel.onRoute = { route in
        switch route {
        case let .toDetail(post):
          router.to(.postDetail(postId: post.id, title: post.title, body: post.body))
        case let .toUserDetail(userId):
          router.to(.userDetail(userId: userId))
        case .toFilter:
          showingFilter = true
        case .toProfile:
          router.switchTab(.profile)
        }
      }
    }
    .task {
      await viewModel.doAction(.view(PostListViewModel.ViewAction.isFirstAppear))
    }
  }
}

// MARK: - Subviews

private extension PostListView {
  @ViewBuilder
  func postsList() -> some View {
    List(viewModel.state.posts) { post in
      // Build the typed actions here (not inside PostRow's closures): a qualified
      // `PostListViewModel.ViewAction` ref inside a passed-in closure gets mangled by Skip into
      // `MainActor.run { PostListViewModel }`. As captured locals, the closures stay clean.
      let tapAction: PostListViewModel.ViewAction = .postDidTap(post)
      let userTapAction: PostListViewModel.ViewAction = .userDidTap(post.userId)
      PostRow(post: post) {
        Task { await viewModel.doAction(.view(tapAction)) }
      } onUserTap: {
        Task { await viewModel.doAction(.view(userTapAction)) }
      }
    }
  }

  struct PostRow: View {
    let post: PostListViewModel.Post
    // @MainActor here is unchanged from MVVMR — it is NOT the Skip fix. The actual fix lives in
    // postsList() above, where the typed action is built as a local: a qualified
    // `PostListViewModel.ViewAction` ref written *inside* these passed-in closures gets mangled by
    // Skip into `MainActor.run { PostListViewModel }` and fails to compile — verified to happen
    // regardless of @MainActor. Building the action as a local outside the closure avoids it.
    let onTap: @MainActor () -> Void
    let onUserTap: @MainActor () -> Void

    var body: some View {
      VStack(alignment: .leading, spacing: 4) {
        VStack(alignment: .leading, spacing: 4) {
          Text(post.title)
            .font(.headline)
            .foregroundStyle(.primary)
          Text(post.body)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        #if !SKIP
        // contentShape isn't available in SkipUI yet; Compose already makes the whole box tappable.
        .contentShape(Rectangle())
        #endif
        .onTapGesture { onTap() }

        Button("User \(post.userId)") {
          onUserTap()
        }
        .font(.caption)
        .foregroundStyle(Color.accentColor)
        .buttonStyle(.plain)
      }
      .padding(.vertical, 4)
    }
  }
}

#if DEBUG
#Preview {
  let vm = PostListViewModel()
  vm.state.posts = PostListViewModel.Post.mocks
  return NavigationStack {
    PostListView(viewModel: vm)
  }
  .environment(AppRouter())
}
#endif
