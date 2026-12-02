import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = AccountsModel()

    /// macOS delivers claude:// links here while this app is their handler (during a sign-in).
    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            Log.write("link received: \(Log.redact(url.absoluteString))")
            model.route(url.absoluteString)
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        model.restoreLinkHandler()
    }
}

@main
struct ClaudeAccountsApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra {
            PanelView(model: delegate.model)
        } label: {
            Image(systemName: "person.2.circle")
        }
        .menuBarExtraStyle(.window)
    }
}
