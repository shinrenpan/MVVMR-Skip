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
        ContentUnavailableView(message, systemImage: "exclamationmark.triangle")
      default:
        postsList()
      }
    }
    .navigationTitle(viewModel.state.filterUserId.map { "User \($0)'s Posts" } ?? "Posts")
    .toolbar {
      ToolbarItem(placement: .topBarLeading) {
        Button("Profile") {
          Task { await viewModel.doAction(.view(.toProfile)) }
        }
      }
      ToolbarItem(placement: .topBarTrailing) {
        Button("Filter") {
          Task { await viewModel.doAction(.view(.showFilter)) }
        }
      }
    }
    .sheet(isPresented: $showingFilter) {
      NavigationStack {
        PostFilterView { callback in          // onCallback 在父 View 解析（async）
          showingFilter = false
          switch callback {
          case let .didSelectUser(user):
            await viewModel.doAction(.view(.didFilterUser(user.id)))
          case .showAll:
            await viewModel.doAction(.view(.clearFilter))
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
          router.to(.postDetail(id: post.id, title: post.title, body: post.body))
        case let .toUserDetail(userId):
          router.to(.userDetail(id: userId))
        case .toFilter:
          showingFilter = true
        case .toProfile:
          router.switchTab(.profile)
        }
      }
    }
    .task {
      await viewModel.doAction(.view(.isFirstAppear))
    }
  }
}

// MARK: - Subviews

private extension PostListView {
  @ViewBuilder
  func postsList() -> some View {
    List(viewModel.state.posts) { post in
      PostRow(post: post) {
        Task { await viewModel.doAction(.view(.postDidTap(post))) }
      } onUserTap: {
        Task { await viewModel.doAction(.view(.userDidTap(post.userId))) }
      }
    }
  }

  struct PostRow: View {
    let post: PostListViewModel.Post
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
