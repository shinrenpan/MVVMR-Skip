import SwiftUI

struct SettingsView: View {
  // close 用 @Environment(\.dismiss)：sheet（從 Profile）與 fullScreenCover（從 deeplink）都能關。
  @Environment(\.dismiss) private var dismiss
  @State private var viewModel = SettingsViewModel()

  var body: some View {
    List {
      Section("一般") {
        LabeledContent("版本", value: "1.0.0")
        LabeledContent("Build", value: "1")
      }
    }
    .navigationTitle("設定")
    .toolbar {
      ToolbarItem(placement: .topBarLeading) {
        Button("關閉") {
          Task { await viewModel.doAction(.view(SettingsViewModel.ViewAction.close)) }
        }
      }
    }
    .onAppear {
      viewModel.onRoute = { route in
        switch route {
        case .close:
          dismiss()
        }
      }
    }
  }
}

#if DEBUG
#Preview {
  NavigationStack {
    SettingsView()
  }
}
#endif
