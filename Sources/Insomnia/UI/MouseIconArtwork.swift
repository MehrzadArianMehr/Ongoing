import CoreGraphics
import Foundation

/// The pink mouse used for the app tile and the README.
enum MouseIconArtwork {
    static let canvas = AppIconArtwork.canvas
    private static let body = CGRect(x: 304, y: 213, width: 416, height: 598)
    private static let wheel = CGRect(x: 485, y: 280, width: 54, height: 96)
    private static let pink = BrandPalette.RGB(hex: 0xF77CAA)
    private static let darkPink = BrandPalette.RGB(hex: 0xBD3469)
    private static let tile = AppIconArtwork.tile

    static func render(pixels: Int) -> CGImage? {
        guard let ctx = CGContext(
            data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        let scale = CGFloat(pixels) / canvas
        ctx.translateBy(x: 0, y: CGFloat(pixels))
        ctx.scaleBy(x: scale, y: -scale)
        let corner = tile.width * AppIconArtwork.cornerShare
        ctx.addPath(CGPath(roundedRect: tile, cornerWidth: corner, cornerHeight: corner, transform: nil))
        ctx.setFillColor(BrandPalette.iconWhite.cgColor)
        ctx.fillPath()
        ctx.addPath(CGPath(roundedRect: body, cornerWidth: 208, cornerHeight: 208, transform: nil))
        ctx.setFillColor(pink.cgColor)
        ctx.fillPath()
        ctx.setStrokeColor(darkPink.cgColor)
        ctx.setLineWidth(30)
        ctx.move(to: CGPoint(x: body.minX, y: 453))
        ctx.addLine(to: CGPoint(x: body.maxX, y: 453))
        ctx.strokePath()
        ctx.addPath(CGPath(roundedRect: wheel, cornerWidth: 27, cornerHeight: 27, transform: nil))
        ctx.setFillColor(darkPink.cgColor)
        ctx.fillPath()
        return ctx.makeImage()
    }

    static func svg() -> String {
        """
        <svg xmlns="http://www.w3.org/2000/svg" width="112" height="112" viewBox="100 100 824 824" role="img" aria-labelledby="title">
          <title id="title">Ongoing — a pink computer mouse on white</title>
          <rect x="100" y="100" width="824" height="824" rx="184.3288" fill="#FFFFFF"/>
          <rect x="304" y="213" width="416" height="598" rx="208" fill="#F77CAA"/>
          <path d="M304 453H720" stroke="#BD3469" stroke-width="30"/>
          <rect x="485" y="280" width="54" height="96" rx="27" fill="#BD3469"/>
        </svg>

        """
    }
}
