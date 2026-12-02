import SwiftUI
import ClaudeAccountsCore

struct PanelView: View {
    @ObservedObject var model: AccountsModel
    @State private var newName = ""
    @State private var newColor = "3B6FD8"
    @State private var adding = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !model.claudeInstalled {
                Text("Claude.app staat niet in /Applications.").foregroundStyle(.red)
            }
            ForEach(model.accounts) { account in
                AccountRow(account: account, model: model)
            }
            Divider()
            if adding { addForm } else {
                Button { adding = true } label: { Label("Account toevoegen", systemImage: "plus") }
                    .buttonStyle(.borderless)
            }
            if let waiting = model.loggingIn {
                HStack {
                    ProgressView().controlSize(.small)
                    Text("Wacht op login voor \(waiting.name)…").font(.callout)
                    Spacer()
                    Button("Stop") { model.stopLogin(message: "Inloggen gestopt.") }.buttonStyle(.borderless)
                }
            }
            if let message = model.message {
                Text(message).font(.caption).foregroundStyle(.secondary).textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Divider()
            HStack {
                Button("Sluit alle accounts") { model.quitAll() }
                Spacer()
                Button("Stop app") { NSApp.terminate(nil) }
            }
            .buttonStyle(.borderless)
            .font(.callout)
        }
        .padding(14)
        .frame(width: 320)
        .onAppear { model.refresh() }
    }

    private var addForm: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Naam, bv. Klant A", text: $newName)
                .textFieldStyle(.roundedBorder)
                .onSubmit(save)
            HStack(spacing: 6) {
                ForEach(model.palette, id: \.self) { hex in
                    Circle().fill(Color(hex: hex)).frame(width: 18, height: 18)
                        .overlay(Circle().stroke(Color.primary, lineWidth: newColor == hex ? 2 : 0))
                        .onTapGesture { newColor = hex }
                        .accessibilityLabel("Kleur \(hex)")
                }
            }
            HStack {
                Button("Annuleer") { adding = false; newName = ""; model.message = nil }
                Spacer()
                Button("Toevoegen", action: save).keyboardShortcut(.defaultAction)
                    .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }

    private func save() {
        if model.add(name: newName, colorHex: newColor) {
            newName = ""
            adding = false
        }
    }
}

private struct AccountRow: View {
    let account: Account
    @ObservedObject var model: AccountsModel
    @State private var confirmRemove = false

    var body: some View {
        let isOpen = model.pid(of: account) != nil
        HStack(spacing: 8) {
            Circle().fill(Color(hex: account.colorHex)).frame(width: 10, height: 10)
            VStack(alignment: .leading, spacing: 1) {
                Text(account.name).fontWeight(.medium)
                Text(isOpen ? "Open" : "Dicht").font(.caption)
                    .foregroundStyle(isOpen ? Color.green : Color.secondary)
            }
            Spacer()
            if isOpen {
                Button("Toon") { model.activate(account) }
                Button("Sluit") { model.quit(account) }
            } else {
                Button("Open") { model.open(account) }
            }
            Menu {
                if !account.isDefault {
                    Button("Inloggen in dit venster") {
                        if !isOpen { model.open(account) }
                        model.startLogin(account)
                    }
                }
                Button("Kopieer terminalcommando") { model.copyTerminalCommand(account) }
                if !account.isDefault {
                    Button("Verwijder uit lijst…", role: .destructive) { confirmRemove = true }
                }
            } label: { Image(systemName: "ellipsis") }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .accessibilityLabel("Meer voor \(account.name)")
        }
        .controlSize(.small)
        .confirmationDialog("\(account.name) uit de lijst halen?", isPresented: $confirmRemove) {
            Button("Verwijder", role: .destructive) { model.remove(account) }
        } message: {
            Text("De login en chats blijven bewaard. Voeg dezelfde naam opnieuw toe om ze terug te krijgen.")
        }
    }
}

extension Color {
    init(hex: String) {
        let n = Int(hex, radix: 16) ?? 0x5C6470
        self.init(red: Double((n >> 16) & 255) / 255, green: Double((n >> 8) & 255) / 255, blue: Double(n & 255) / 255)
    }
}
