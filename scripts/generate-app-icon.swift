import CoreGraphics
import Foundation
import ImageIO

/// Writes the app icon files from one piece of artwork. Not part of the
/// SwiftPM targets: scripts/generate-app-icon.sh compiles and runs it.
///
///   generate-app-icon --artwork PATH --png PATH --iconset DIR --readme PATH
///
/// The artwork is an image of the rounded tile on a transparent background,
/// at any size and with any margin. The tile is measured along the image's
/// centre lines and placed on Apple's macOS icon grid, 824 of 1024 units
/// with a 100-unit margin that holds the artwork's own shadow. Output
/// depends only on the artwork.
@main
struct GenerateAppIcon {
    static let canvas = 1024
    static let tileSide: CGFloat = 824
    /// Pixels at or above this alpha belong to the tile, not its shadow.
    static let tileAlpha: UInt8 = 200
    /// Export noise around the shadow, invisible but not transparent.
    static let noiseAlpha: UInt8 = 4
    static let readmePixels = 512

    /// File name and pixel size of each iconset member.
    static let iconset: [(name: String, pixels: Int)] = [
        ("icon_16x16", 16), ("icon_16x16@2x", 32),
        ("icon_32x32", 32), ("icon_32x32@2x", 64),
        ("icon_128x128", 128), ("icon_128x128@2x", 256),
        ("icon_256x256", 256), ("icon_256x256@2x", 512),
        ("icon_512x512", 512), ("icon_512x512@2x", 1024),
    ]

    static let usage = "usage: generate-app-icon --artwork PATH --png PATH --iconset DIR --readme PATH"

    struct Failure: Error, CustomStringConvertible {
        let description: String
    }

    static func main() throws {
        var options: [String: String] = [:]
        var args = CommandLine.arguments.dropFirst()
        while let flag = args.popFirst() {
            guard ["--artwork", "--png", "--iconset", "--readme"].contains(flag), let value = args.popFirst() else {
                throw Failure(description: usage)
            }
            options[flag] = value
        }
        guard let artwork = options["--artwork"], let png = options["--png"],
              let iconsetDir = options["--iconset"], let readme = options["--readme"] else {
            throw Failure(description: usage)
        }

        let master = try onIconGrid(read(URL(fileURLWithPath: artwork)))
        try write(master, to: URL(fileURLWithPath: png))
        let dir = URL(fileURLWithPath: iconsetDir, isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        for member in iconset {
            try write(scaled(master, to: member.pixels), to: dir.appendingPathComponent("\(member.name).png"))
        }
        try write(scaled(master, to: readmePixels), to: URL(fileURLWithPath: readme))
    }

    static func read(_ url: URL) throws -> CGImage {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            throw Failure(description: "could not read \(url.path)")
        }
        return image
    }

    static func context(_ pixels: (width: Int, height: Int)) throws -> CGContext {
        guard let ctx = CGContext(
            data: nil, width: pixels.width, height: pixels.height, bitsPerComponent: 8, bytesPerRow: pixels.width * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            throw Failure(description: "could not create a \(pixels.width)x\(pixels.height) bitmap")
        }
        ctx.interpolationQuality = .high
        return ctx
    }

    static func finish(_ ctx: CGContext) throws -> CGImage {
        guard let image = ctx.makeImage() else { throw Failure(description: "could not rasterise the icon") }
        return image
    }

    /// The tile's rectangle in `image`, in CoreGraphics' y-up pixels.
    static func tile(in image: CGImage) throws -> CGRect {
        let (w, h) = (image.width, image.height)
        let ctx = try context((w, h))
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        let bytes = ctx.data!.assumingMemoryBound(to: UInt8.self)
        // Row 0 of the bitmap is the top of the image.
        let columns = (0..<w).filter { bytes[((h / 2) * w + $0) * 4 + 3] >= tileAlpha }
        let rows = (0..<h).filter { bytes[($0 * w + w / 2) * 4 + 3] >= tileAlpha }
        guard let left = columns.first, let right = columns.last, let top = rows.first, let bottom = rows.last else {
            throw Failure(description: "the artwork has no opaque tile across its centre")
        }
        let rect = CGRect(x: left, y: h - 1 - bottom, width: right - left + 1, height: bottom - top + 1)
        guard abs(rect.width - rect.height) <= rect.width * 0.02 else {
            throw Failure(description: "the artwork's tile is \(Int(rect.width))x\(Int(rect.height)), not square")
        }
        guard left > 0, right < w - 1 else {
            throw Failure(description: "the artwork needs a transparent background around the tile")
        }
        return rect
    }

    /// The artwork at 1024 pixels with its tile on the icon grid.
    static func onIconGrid(_ artwork: CGImage) throws -> CGImage {
        let tile = try tile(in: artwork)
        let scale = tileSide / max(tile.width, tile.height)
        let ctx = try context((canvas, canvas))
        let middle = CGFloat(canvas) / 2
        ctx.draw(artwork, in: CGRect(
            x: middle - tile.midX * scale, y: middle - tile.midY * scale,
            width: CGFloat(artwork.width) * scale, height: CGFloat(artwork.height) * scale
        ))
        let bytes = ctx.data!.assumingMemoryBound(to: UInt8.self)
        for pixel in stride(from: 0, to: canvas * canvas * 4, by: 4) where bytes[pixel + 3] <= noiseAlpha {
            for channel in 0..<4 { bytes[pixel + channel] = 0 }
        }
        return try finish(ctx)
    }

    /// Halves the image until it is less than twice the target, so every
    /// source pixel counts towards the small members.
    static func scaled(_ image: CGImage, to pixels: Int) throws -> CGImage {
        var image = image
        while image.width != pixels {
            let side = max(pixels, image.width / 2)
            let ctx = try context((side, side))
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
            image = try finish(ctx)
        }
        return image
    }

    static func write(_ image: CGImage, to url: URL) throws {
        guard let destination = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil) else {
            throw Failure(description: "could not open \(url.path) for writing")
        }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else {
            throw Failure(description: "could not write \(url.path)")
        }
    }
}
