import SwiftUI
import UIKit

/// Plays a stack of images as an animation inside a WidgetKit view using only
/// public APIs and the automatic updates of timer-styled text.
@available(iOS 17.0, *)
public struct FramePlayer<Background: View>: View {
    private let frames: [UIImage]
    private let epoch: Date
    private let inset: CGFloat
    private let background: Background

    @Environment(\.isLuminanceReduced) private var dimmed
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates a frame player.
    ///
    /// The animation loops every two seconds, so `frames.count` must be even and
    /// at least 2; the frame rate is `frames.count / 2` FPS. If the array does not
    /// satisfy that, or when reduce motion or low luminance is active, the first
    /// frame is shown statically.
    ///
    /// - Parameters:
    ///   - frames: Frames in playback order.
    ///   - epoch: A reference date in the past (for example
    ///     `entry.date.addingTimeInterval(-60)`). It aligns all frame gates.
    ///   - inset: Vertical inset subtracted from the height when computing the
    ///     square playback area.
    ///   - background: Static background filling the widget. It is also rendered
    ///     once into an opaque patch that erases transparent pixels of frames.
    public init(
        frames: [UIImage],
        epoch: Date,
        inset: CGFloat = 0,
        @ViewBuilder background: () -> Background
    ) {
        GateFont.registerIfNeeded()
        self.frames = frames
        self.epoch = epoch
        self.inset = inset
        self.background = background()
    }

    public var body: some View {
        background.overlay {
            GeometryReader { proxy in
                let size = proxy.size
                let side = min(size.width, size.height - 2 * inset)
                if side > 0 {
                    ZStack {
                        if canAnimate, let patch = Self.patch(
                            background: background, size: size, side: side
                        ) {
                            let half = frames.count / 2
                            layer(0, patch: patch)
                            overlays(1..<half, patch: patch, side: side)
                            ZStack {
                                layer(half, patch: patch)
                                overlays((half + 1)..<frames.count, patch: patch, side: side)
                            }
                            .mask { gate(half, side: side) }
                        } else if let first = frames.first {
                            Image(uiImage: first).resizable()
                        }
                    }
                    .frame(width: side, height: side)
                    .position(x: size.width / 2, y: size.height / 2)
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }

    private var canAnimate: Bool {
        !reduceMotion && !dimmed && frames.count >= 2 && frames.count.isMultiple(of: 2)
    }

    private var step: TimeInterval {
        2 / Double(max(frames.count, 1))
    }

    private func overlays(_ indices: Range<Int>, patch: UIImage, side: CGFloat) -> some View {
        ForEach(indices, id: \.self) { index in
            layer(index, patch: patch).mask { gate(index, side: side) }
        }
    }

    private func gate(_ index: Int, side: CGFloat) -> some View {
        Gate(
            start: epoch.addingTimeInterval(Double(index) * step),
            side: 32
        )
        .scaleEffect((side + 4) / 32)
        .frame(width: side, height: side)
    }

    private func layer(_ index: Int, patch: UIImage) -> some View {
        Image(uiImage: frames[index]).resizable()
            .background { Image(uiImage: patch).resizable() }
    }

    // The background is static. Cache only the opaque area needed to erase the
    // previous frame, at most one per supported widget size in this process.
    @MainActor
    private static func patch(background: Background, size: CGSize, side: CGFloat) -> UIImage? {
        let key = "\(String(reflecting: Background.self))/\(size.width)x\(size.height)/\(side)" as NSString
        if let cached = PatchCache.shared.object(forKey: key) { return cached }
        // Use an integral raster extent. Clipping a fractional last pixel
        // against an opaque renderer can produce a dark seam on 3x displays.
        let extent = (side * 2).rounded(.up) / 2
        let renderer = ImageRenderer(content: background
            .frame(width: size.width, height: size.height)
            .frame(width: extent, height: extent))
        renderer.scale = 2
        renderer.isOpaque = true
        guard let image = renderer.uiImage else { return nil }
        if let cg = image.cgImage {
            PatchCache.shared.setObject(image, forKey: key, cost: cg.bytesPerRow * cg.height)
        }
        return image
    }
}

@MainActor
private enum PatchCache {
    static let shared: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 2
        cache.totalCostLimit = 2 * 1024 * 1024
        return cache
    }()
}
