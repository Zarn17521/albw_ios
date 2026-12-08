#if canImport(Metal)
import Metal

/// Minimal Metal capability probe. Rendering/game integration is not implemented yet.
public struct ALBWMetalDevice {
    public let device: MTLDevice
    public let commandQueue: MTLCommandQueue

    public init?() {
        guard let device = MTLCreateSystemDefaultDevice(),
              let commandQueue = device.makeCommandQueue() else {
            return nil
        }
        self.device = device
        self.commandQueue = commandQueue
    }
}
#endif
