import Foundation

/// Resolves an app-owned location for user-provided game data.
/// This type never downloads, bundles, or uploads game data.
public struct ALBWGameDataLocator: Sendable {
    public let fileManager: FileManager

    public init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    public func importDirectory() throws -> URL {
        let base = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let directory = base.appendingPathComponent("ALBW", isDirectory: true)
            .appendingPathComponent("GameData", isDirectory: true)
        try fileManager.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        return directory
    }
}
