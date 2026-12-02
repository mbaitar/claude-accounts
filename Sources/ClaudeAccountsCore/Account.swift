import Foundation

public struct Account: Codable, Hashable, Identifiable, Sendable {
    public var name: String
    public var colorHex: String
    public var isDefault: Bool
    public var id: String { name }

    public init(name: String, colorHex: String, isDefault: Bool = false) {
        self.name = name
        self.colorHex = colorHex
        self.isDefault = isDefault
    }

    /// The account Claude Desktop already uses, on its normal data folder.
    public static let standard = Account(name: "Standaard", colorHex: "C96442", isDefault: true)
}

public enum NameRule {
    /// nil when the name is usable, else a Dutch message.
    public static func validate(_ name: String) -> String? {
        if name.range(of: #"^[A-Za-z0-9][A-Za-z0-9 _-]{0,29}$"#, options: .regularExpression) == nil {
            return "Gebruik 1 tot 30 letters, cijfers, spaties, - of _, en begin met een letter of cijfer."
        }
        if name.hasSuffix(" ") { return "De naam mag niet op een spatie eindigen." }
        if name.lowercased().hasSuffix("3p") { return "Namen op '3p' botsen met een map die Claude zelf maakt." }
        return nil
    }
}

public func dataFolder(for account: Account, support: URL) -> URL {
    support.appendingPathComponent(account.isDefault ? "Claude" : "Claude-\(account.name)")
}

/// Arguments for /usr/bin/open. The default account starts without a flag, so it keeps its normal folder.
public func launchArguments(for account: Account, claudeApp: String, support: URL) -> [String] {
    var args = ["-n", "-a", claudeApp]
    if !account.isDefault {
        args += ["--args", "--user-data-dir=\(dataFolder(for: account, support: support).path)"]
    }
    return args
}
