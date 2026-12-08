import Foundation

public enum ALBWFrameRate: Int, CaseIterable, Sendable {
    case fps30 = 30
    case fps60 = 60
}

public struct ALBWConfiguration: Equatable, Sendable {
    public var preferredFrameRate: ALBWFrameRate
    public var prefersLandscape: Bool

    public init(
        preferredFrameRate: ALBWFrameRate = .fps60,
        prefersLandscape: Bool = true
    ) {
        self.preferredFrameRate = preferredFrameRate
        self.prefersLandscape = prefersLandscape
    }
}
