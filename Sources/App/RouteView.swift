import SwiftUI

struct RouteView: View {
  let route: AppRoute

  var body: some View {
    switch route {
    case let .postDetail(id, title, body):
      PostDetailView(id: id, title: title, body: body)
    case let .userDetail(id):
      UserDetailView(userId: id)
    case .settings:
      SettingsView()
    }
  }
}
