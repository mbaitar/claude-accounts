import Foundation

public enum StoreError: Error, Equatable {
    case message(String)
}

/// Keeps the added accounts in a JSON file. "Standaard" is always first and never stored.
public final class AccountStore {
    private let file: URL

    public init(file: URL) { self.file = file }

    public func load() -> [Account] {
        [.standard] + stored()
    }

    public func add(_ account: Account) throws {
        if let problem = NameRule.validate(account.name) { throw StoreError.message(problem) }
        if load().contains(where: { $0.name.lowercased() == account.name.lowercased() }) {
            throw StoreError.message("Er bestaat al een account met de naam \(account.name).")
        }
        try save(stored() + [account])
    }

    public func remove(name: String) throws {
        try save(stored().filter { $0.name != name })
    }

    private func stored() -> [Account] {
        guard let data = try? Data(contentsOf: file) else { return [] }
        return (try? JSONDecoder().decode([Account].self, from: data)) ?? []
    }

    private func save(_ accounts: [Account]) throws {
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(accounts).write(to: file, options: .atomic)
    }
}
