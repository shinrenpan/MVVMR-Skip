import SwiftUI

struct PostDetailView: View {
  // 顯示型 View：自己 @State 持有 VM（從 route 的 primitive 組裝）。
  @State private var viewModel: PostDetailViewModel

  init(id: Int, title: String, body: String) {
    let post = PostDetailViewModel.Post(id: id, title: title, body: body)
    self._viewModel = State(initialValue: PostDetailViewModel(post: post))
  }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 16) {
        Text(viewModel.state.post.title)
          .font(.title2)
          .fontWeight(.bold)

        Divider()

        Text(viewModel.state.post.body)
          .font(.body)
          .foregroundStyle(.secondary)
          .lineSpacing(4)
      }
      .padding()
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .navigationTitle("Post \(viewModel.state.post.id)")
    .navigationBarTitleDisplayMode(.inline)
  }
}

#if DEBUG
#Preview {
  NavigationStack {
    PostDetailView(id: 1, title: "Understanding MVVMR", body: "A pure-SwiftUI evolution of MVVMC.")
  }
}
#endif
