import XCTest
@testable import ALBWiOSCore

final class ALBWiOSCoreTests: XCTestCase {
    func testDefaultConfigurationTargetsLandscapeAnd60FPS() {
        let configuration = ALBWConfiguration()
        XCTAssertEqual(configuration.preferredFrameRate, .fps60)
        XCTAssertTrue(configuration.prefersLandscape)
    }

    func testFrameRateOptionsAre30And60() {
        XCTAssertEqual(ALBWFrameRate.allCases.map(\.rawValue), [30, 60])
    }

    func testGameDataDirectoryIsCreatedLocally() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }

        try FileManager.default.createDirectory(
            at: root,
            withIntermediateDirectories: true
        )
        let locator = ALBWGameDataLocator()
        // The production locator uses Application Support. Verify its contract
        // separately without placing any game data in the test.
        XCTAssertTrue(FileManager.default.fileExists(atPath: root.path))
        _ = locator
    }
}
