import CoreGraphics
import Foundation

/// The cursor from the reference, drawn as translucent glass on a pink tile.
enum HandIconArtwork {
    static let canvas = AppIconArtwork.canvas
    private static let tile = AppIconArtwork.tile
    private static let tileRadius = tile.width * AppIconArtwork.cornerShare
    private static let background = ["FFE0EF", "F694C5", "E464AE"]
    private static let glass = ["FFFFFF", "FFF5FD", "FFFFFF", "EBA9E3", "FFF4FA"]
    private static let glassLocations: [CGFloat] = [0, 0.27, 0.43, 0.78, 1]
    private static let glassOpacity: [CGFloat] = [0.96, 0.65, 0.84, 0.48, 0.96]
    private static let handTransform = CGAffineTransform(a: 2.6, b: 0, c: 0, d: 2.6, tx: -57, ty: -67)

    private static func handPath() -> CGPath {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 191, y: 330))
        func curve(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat, _ x: CGFloat, _ y: CGFloat) {
            path.addCurve(to: CGPoint(x: x, y: y), control1: CGPoint(x: x1, y: y1), control2: CGPoint(x: x2, y: y2))
        }
        curve(196, 316, 188, 308, 174, 295)
        curve(168, 290, 161, 289, 156, 282)
        curve(145, 266, 137, 250, 123, 235)
        curve(107, 218, 123, 195, 142, 202)
        curve(154, 206, 165, 217, 176, 234)
        curve(169, 205, 160, 173, 157, 147)
        curve(154, 130, 159, 117, 172, 117)
        curve(195, 115, 200, 167, 206, 204)
        curve(206, 186, 206, 173, 222, 171)
        curve(242, 167, 246, 184, 246, 202)
        curve(247, 186, 252, 172, 268, 172)
        curve(285, 171, 288, 187, 289, 203)
        curve(293, 191, 302, 185, 311, 188)
        curve(319, 191, 321, 198, 321, 210)
        curve(321, 231, 321, 253, 314, 269)
        curve(307, 287, 283, 296, 290, 330)
        curve(275, 334, 266, 327, 261, 316)
        curve(258, 310, 254, 309, 250, 316)
        curve(245, 324, 242, 330, 231, 330)
        path.addLine(to: CGPoint(x: 191, y: 330))
        path.closeSubpath()
        var transform = handTransform
        return path.copy(using: &transform)!
    }

    private static func groovePath() -> CGPath {
        let path = CGMutablePath()
        for x in [218.0, 245, 274] {
            path.move(to: CGPoint(x: x, y: 242), transform: handTransform)
            path.addLine(to: CGPoint(x: x, y: 289), transform: handTransform)
        }
        return path
    }

    private static let tileStart = CGPoint(x: 193, y: 132)
    private static let tileEnd = CGPoint(x: 837, y: 936)
    private static let glassStart = CGPoint(x: 403, y: 235)
    private static let glassEnd = CGPoint(x: 622, y: 823)

    private static func color(_ hex: String, opacity: CGFloat = 1) -> CGColor {
        BrandPalette.RGB(hex: UInt32(hex, radix: 16)!).cgColor.copy(alpha: opacity)!
    }

    private static func shade(_ path: CGPath, in ctx: CGContext, colors: [CGColor], locations: [CGFloat], from start: CGPoint, to end: CGPoint) {
        let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: colors as CFArray, locations: locations)!
        ctx.saveGState()
        ctx.addPath(path)
        ctx.clip()
        ctx.drawLinearGradient(gradient, start: start, end: end, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        ctx.restoreGState()
    }

    static func render(pixels: Int) -> CGImage? {
        guard let ctx = CGContext(
            data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        let scale = CGFloat(pixels) / canvas
        ctx.translateBy(x: 0, y: CGFloat(pixels))
        ctx.scaleBy(x: scale, y: -scale)
        let tilePath = CGPath(roundedRect: tile, cornerWidth: tileRadius, cornerHeight: tileRadius, transform: nil)
        let hand = handPath()
        let grooves = groovePath()
        shade(tilePath, in: ctx, colors: background.map { color($0) }, locations: [0, 0.58, 1], from: tileStart, to: tileEnd)

        ctx.saveGState()
        ctx.translateBy(x: 4, y: 17)
        ctx.setShadow(offset: .zero, blur: 26 * scale, color: color("75204F", opacity: 0.38))
        ctx.setFillColor(color("9E3A76", opacity: 0.24))
        ctx.addPath(hand)
        ctx.fillPath()
        ctx.restoreGState()

        shade(hand, in: ctx, colors: zip(glass, glassOpacity).map { color($0, opacity: $1) },
              locations: glassLocations, from: glassStart, to: glassEnd)

        // A dark refracted edge under a brighter inset lip leaves the outline
        // readable even in the smallest ICNS members.
        ctx.setLineJoin(.round)
        ctx.addPath(hand)
        ctx.setLineWidth(10)
        ctx.setStrokeColor(color("873767", opacity: 0.48))
        ctx.strokePath()
        let rim = hand.copy(strokingWithWidth: 26, lineCap: .round, lineJoin: .round, miterLimit: 10)
        ctx.saveGState()
        ctx.addPath(hand)
        ctx.clip()
        shade(rim, in: ctx, colors: [color("FFFFFF"), color("FFFFFF", opacity: 0.3), color("FFFFFF", opacity: 0.84)],
              locations: [0, 0.59, 1], from: glassStart, to: glassEnd)
        ctx.restoreGState()

        ctx.setLineCap(.round)
        ctx.setLineWidth(18)
        ctx.setStrokeColor(color("FFFFFF", opacity: 0.69))
        ctx.saveGState()
        ctx.translateBy(x: 0, y: 5)
        ctx.addPath(grooves)
        ctx.strokePath()
        ctx.restoreGState()
        ctx.addPath(grooves)
        ctx.setStrokeColor(color("98366F", opacity: 0.52))
        ctx.setLineWidth(15)
        ctx.strokePath()
        return ctx.makeImage()
    }

    static func svg() -> String {
        let path = AppIconArtwork.pathData(handPath())
        let lines = AppIconArtwork.pathData(groovePath())
        let radius = AppIconArtwork.number(tileRadius)
        return """
        <svg xmlns="http://www.w3.org/2000/svg" width="112" height="112" viewBox="100 100 824 824" role="img" aria-labelledby="title">
          <title id="title">Ongoing — a glass pointer hand on pink</title>
          <defs>
            <linearGradient id="pink" gradientUnits="userSpaceOnUse" x1="193" y1="132" x2="837" y2="936">
              <stop stop-color="#\(background[0])"/><stop offset=".58" stop-color="#\(background[1])"/><stop offset="1" stop-color="#\(background[2])"/>
            </linearGradient>
            <linearGradient id="glass" gradientUnits="userSpaceOnUse" x1="403" y1="235" x2="622" y2="823">
              <stop stop-color="#FFFFFF" stop-opacity=".96"/><stop offset=".27" stop-color="#FFF5FD" stop-opacity=".65"/>
              <stop offset=".43" stop-color="#FFFFFF" stop-opacity=".84"/><stop offset=".78" stop-color="#EBA9E3" stop-opacity=".48"/>
              <stop offset="1" stop-color="#FFF4FA" stop-opacity=".96"/>
            </linearGradient>
            <linearGradient id="rim" gradientUnits="userSpaceOnUse" x1="403" y1="235" x2="622" y2="823">
              <stop stop-color="white"/><stop offset=".59" stop-color="white" stop-opacity=".3"/><stop offset="1" stop-color="white" stop-opacity=".84"/>
            </linearGradient>
            <path id="hand" d="\(path)"/>
            <clipPath id="inside"><use href="#hand"/></clipPath>
            <filter id="shadow" x="-25%" y="-25%" width="150%" height="155%"><feGaussianBlur stdDeviation="17"/></filter>
          </defs>
          <rect x="100" y="100" width="824" height="824" rx="\(radius)" fill="url(#pink)"/>
          <use href="#hand" transform="translate(4 17)" fill="#9E3A76" opacity=".52" filter="url(#shadow)"/>
          <use href="#hand" fill="url(#glass)" stroke="#873767" stroke-opacity=".48" stroke-width="10" stroke-linejoin="round"/>
          <use href="#hand" fill="none" stroke="url(#rim)" stroke-width="26" clip-path="url(#inside)"/>
          <path d="\(lines)" transform="translate(0 5)" fill="none" stroke="white" stroke-opacity=".69" stroke-width="18" stroke-linecap="round"/>
          <path d="\(lines)" fill="none" stroke="#98366F" stroke-opacity=".52" stroke-width="15" stroke-linecap="round"/>
        </svg>

        """
    }
}
