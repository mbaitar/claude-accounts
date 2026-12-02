import SwiftUI

@main
struct ClaudeAccountsApp: App {
    @StateObject private var model = AccountsModel()

    var body: some Scene {
        MenuBarExtra {
            PanelView(model: model)
        } label: {
            Image(systemName: "person.2.circle")
        }
        .menuBarExtraStyle(.window)
    }
}
