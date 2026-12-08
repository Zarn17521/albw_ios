import SwiftUI
import MetalKit
import UniformTypeIdentifiers

@main
struct ALBWiOSApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct ContentView: View {
    @State private var showingImporter = false
    @State private var gameDataStatus = "Game data not imported"
    @State private var importError: String?
    @State private var touchStatus = "Touch Screen: ready"

    var body: some View {
        GeometryReader { geometry in
            let screenHeight = min(geometry.size.height - 76, (geometry.size.width - 14) / 3)
            let safeScreenHeight = max(120, screenHeight)

            ZStack {
                Color.black.ignoresSafeArea()
                VStack(spacing: 12) {
                    header
                    HStack(spacing: 14) {
                        ScreenPanel(title: "TOP SCREEN", subtitle: "Main gameplay", aspect: 5.0 / 3.0)
                            .frame(width: safeScreenHeight * 5.0 / 3.0, height: safeScreenHeight)

                        ScreenPanel(title: "BOTTOM SCREEN", subtitle: touchStatus, aspect: 4.0 / 3.0)
                            .frame(width: safeScreenHeight * 4.0 / 3.0, height: safeScreenHeight)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                touchStatus = "Touch Screen: tapped"
                            }
                            .gesture(
                                DragGesture(minimumDistance: 4)
                                    .onChanged { value in
                                        touchStatus = String(
                                            format: "Touch: %.0f, %.0f",
                                            value.location.x,
                                            value.location.y
                                        )
                                    }
                                    .onEnded { _ in
                                        touchStatus = "Touch Screen: ready"
                                    }
                            )
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    HStack(spacing: 12) {
                        Text(gameDataStatus)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        Spacer(minLength: 4)
                        Button {
                            showingImporter = true
                        } label: {
                            Label("Import Game Data", systemImage: "folder")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .background(Color.cyan, in: Capsule())
                                .foregroundStyle(.black)
                        }
                    }

                    if let importError {
                        Text(importError)
                            .font(.caption2)
                            .foregroundStyle(.red)
                            .lineLimit(2)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: [.folder],
            allowsMultipleSelection: false,
            onCompletion: handleImport
        )
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("THE LEGEND OF ZELDA")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(2)
                    .foregroundStyle(.cyan)
                Text("A Link Between Worlds")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
            }
            Spacer()
            Text("DUAL SCREEN")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .tracking(1.2)
                .foregroundStyle(.cyan)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .overlay(Capsule().stroke(Color.cyan.opacity(0.6), lineWidth: 1))
        }
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        do {
            guard let source = try result.get().first else { return }
            let hasAccess = source.startAccessingSecurityScopedResource()
            defer {
                if hasAccess { source.stopAccessingSecurityScopedResource() }
            }

            let destination = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            .appendingPathComponent("ALBW", isDirectory: true)
            .appendingPathComponent("GameData", isDirectory: true)

            try FileManager.default.createDirectory(
                at: destination.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.copyItem(at: source, to: destination)
            gameDataStatus = "Imported: \(source.lastPathComponent)"
            importError = nil
        } catch {
            importError = "Import failed: \(error.localizedDescription)"
        }
    }
}

private struct ScreenPanel: View {
    let title: String
    let subtitle: String
    let aspect: CGFloat

    var body: some View {
        VStack(spacing: 6) {
            MetalPreview()
                .aspectRatio(aspect, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay {
                    VStack(spacing: 5) {
                        Image(systemName: title == "TOP SCREEN" ? "gamecontroller.fill" : "hand.tap.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.cyan)
                        Text(title)
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .tracking(1)
                        Text("Renderer ready · Engine pending")
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)
                    }
                    .allowsHitTesting(false)
                }
            Text(subtitle)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding(7)
        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.12), lineWidth: 1))
    }
}

private struct MetalPreview: UIViewRepresentable {
    func makeUIView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: MTLCreateSystemDefaultDevice())
        view.clearColor = MTLClearColor(red: 0.025, green: 0.055, blue: 0.075, alpha: 1)
        view.colorPixelFormat = .bgra8Unorm
        view.preferredFramesPerSecond = 60
        view.enableSetNeedsDisplay = false
        view.isPaused = false
        view.delegate = context.coordinator
        return view
    }

    func updateUIView(_ uiView: MTKView, context: Context) {}

    func makeCoordinator() -> Renderer {
        Renderer()
    }

    final class Renderer: NSObject, MTKViewDelegate {
        private var commandQueue: MTLCommandQueue?

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

        func draw(in view: MTKView) {
            if commandQueue == nil {
                commandQueue = view.device?.makeCommandQueue()
            }
            guard let pass = view.currentRenderPassDescriptor,
                  let commandBuffer = commandQueue?.makeCommandBuffer(),
                  let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: pass) else {
                return
            }
            encoder.endEncoding()
            if let drawable = view.currentDrawable {
                commandBuffer.present(drawable)
            }
            commandBuffer.commit()
        }
    }
}
