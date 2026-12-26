import AppKit
import SwiftUI

/// The app's colors, artwork and measures. Shapes nest: the inner corner is
/// the outer one less the gap between them, as in macOS 27.
enum Look {
    static let accent = Color(brand: .init(hex: 0xFF2D62))
    static let accentLight = Color(brand: .init(hex: 0xFF7A55))
    static let deep = Color(brand: .init(hex: 0x4A0420))
    /// The settings page, light and dark.
    static let page = Color(nsColor: NSColor(name: nil) { appearance in
        let dark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
        return NSColor(Color(brand: .init(hex: dark ? 0x1C0A10 : 0xFFF3F1)))
    })

    static let accentFill = LinearGradient(colors: [accentLight, accent], startPoint: .top, endPoint: .bottom)
    /// The popover: black, with the accent glowing up from below.
    static let night = LinearGradient(colors: [.black, .black, deep], startPoint: .top, endPoint: .bottom)

    /// The corner of a card, and of a control inside one.
    static let card: CGFloat = 14
    static let control: CGFloat = 9

    /// The rendered artwork. Missing in a bare `swift run`, which then
    /// shows the glow alone.
    @MainActor static let hero = Bundle.main.url(forResource: "Hero", withExtension: "png").flatMap(NSImage.init(contentsOf:))
}

/// The artwork over its own light.
struct HeroArt: View {
    let size: CGFloat
    /// Dimmed while nothing keeps the Mac awake.
    var lit = true

    var body: some View {
        ZStack {
            RadialGradient(colors: [Look.accent.opacity(lit ? 0.6 : 0.25), .clear], center: .center, startRadius: 0, endRadius: size * 0.6)
                .frame(width: size * 1.3, height: size * 1.3)
            if let hero = Look.hero {
                Image(nsImage: hero).resizable().interpolation(.high).scaledToFit()
                    .frame(width: size, height: size)
                    .saturation(lit ? 1 : 0.55)
                    .brightness(lit ? 0 : -0.12)
            }
        }
        .frame(width: size, height: size)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// How much of the session is left, as the lit part of a radio dial.
struct TimeScale: View {
    let fraction: Double
    private static let count = 45

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(0..<Self.count, id: \.self) { index in
                let on = Double(index) < fraction * Double(Self.count)
                Capsule()
                    .fill(on ? AnyShapeStyle(Look.accentLight) : AnyShapeStyle(Color.white.opacity(0.18)))
                    .frame(width: 2, height: index % 5 == 0 ? 14 : 9)
                if index < Self.count - 1 { Spacer(minLength: 0) }
            }
        }
        .frame(height: 14)
        .accessibilityHidden(true)
    }
}

/// A darker rim with a brighter top edge.
struct Rim: ViewModifier {
    var radius: CGFloat = Look.control
    var isShown = true

    func shown(_ shown: Bool) -> Rim { Rim(radius: radius, isShown: shown) }

    func body(content: Content) -> some View {
        content.overlay {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(LinearGradient(colors: [.white.opacity(0.32), .white.opacity(0.06)], startPoint: .top, endPoint: .bottom), lineWidth: 0.75)
                .opacity(isShown ? 1 : 0)
                .allowsHitTesting(false)
        }
    }
}
