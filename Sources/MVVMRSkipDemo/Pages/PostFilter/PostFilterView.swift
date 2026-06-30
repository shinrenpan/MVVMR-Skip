import SwiftUI

struct PostFilterView: View {
  // 子 → 父結果回傳（onCallback）由父 View 傳入；route 是值、callback 是 behavior，留在持有兩端 VM 的父。
  var onCallback: (@MainActor (PostFilterViewModel.Callback) async -> Void)?

  @State private var viewModel = PostFilterViewModel()

  init(onCallback: (@MainActor (PostFilterViewModel.Callback) async -> Void)? = nil) {
    self.onCallback = onCallback
  }

  var body: some View {
    List {
      Button("Show All") {
        Task { await viewModel.doAction(.view(PostFilterViewModel.ViewAction.showAll)) }
      }
      ForEach(viewModel.state.users) { user in
        Button(user.displayName) {
          Task { await viewModel.doAction(.view(PostFilterViewModel.ViewAction.didSelectUser(user))) }
        }
      }
    }
    .navigationBarBackButtonHidden(true)
    .navigationTitle("Filter by User")
    .toolbar {
      ToolbarItem(placement: .cancellationAction) {
        Button("Cancel") {
          Task { await viewModel.doAction(.view(PostFilterViewModel.ViewAction.cancel)) }
        }
      }
    }
    .onAppear {
      viewModel.onCallback = { callback in
        await onCallback?(callback)
      }
    }
  }
}

#if DEBUG
#Preview {
  NavigationStack {
    PostFilterView()
  }
}
#endif
