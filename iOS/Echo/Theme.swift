import SwiftUI

/// Echo's identity: warm deep plum backdrop with a bright gold accent for
/// "repeat heat". Distinct from every sibling app's palette (teal/coral
/// Ticker, slate/amber Beacon, charcoal/volt-yellow Volt).
enum ECTheme {
    static let backdrop = Color(red: 0.145, green: 0.086, blue: 0.157)   // deep plum-black
    static let surface = Color(red: 0.204, green: 0.129, blue: 0.216)
    static let surfaceRaised = Color(red: 0.263, green: 0.169, blue: 0.278)
    static let ink = Color(red: 0.965, green: 0.949, blue: 0.961)
    static let inkFaded = Color(red: 0.965, green: 0.949, blue: 0.961).opacity(0.56)
    static let rule = Color.white.opacity(0.10)

    static let gold = Color(red: 0.937, green: 0.737, blue: 0.271)
    static let goldBright = Color(red: 1.0, green: 0.827, blue: 0.373)
    static let cool = Color(red: 0.616, green: 0.545, blue: 0.898)
    static let danger = Color(red: 0.851, green: 0.353, blue: 0.322)

    static let titleFont = Font.system(.title2, design: .rounded).weight(.bold)
    static let headlineFont = Font.system(.headline, design: .rounded).weight(.semibold)

    /// Repeat-heat color ramp: cool violet for rarely-said phrases, climbing
    /// to bright gold "hot" glow the more times a phrase has been logged.
    static func heatColor(count: Int) -> Color {
        let p = min(1.0, Double(count) / 8.0)
        return lerp(cool, goldBright, p)
    }

    static func heatGlowRadius(count: Int) -> CGFloat {
        let p = min(1.0, Double(count) / 8.0)
        return CGFloat(4 + 20 * p)
    }

    private static func lerp(_ a: Color, _ b: Color, _ t: Double) -> Color {
        let t = min(1, max(0, t))
        let ac = UIColor(a).rgba
        let bc = UIColor(b).rgba
        return Color(
            red: ac.r + (bc.r - ac.r) * t,
            green: ac.g + (bc.g - ac.g) * t,
            blue: ac.b + (bc.b - ac.b) * t
        )
    }
}

private extension UIColor {
    var rgba: (r: Double, g: Double, b: Double, a: Double) {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return (Double(r), Double(g), Double(b), Double(a))
    }
}

struct DismissKeyboardOnTap: ViewModifier {
    func body(content: Content) -> some View {
        content.simultaneousGesture(
            TapGesture().onEnded {
                UIApplication.shared.sendAction(
                    #selector(UIResponder.resignFirstResponder),
                    to: nil, from: nil, for: nil
                )
            }
        )
    }
}

extension View {
    func dismissKeyboardOnTap() -> some View {
        modifier(DismissKeyboardOnTap())
    }
}

enum Haptics {
    static var enabled: Bool = true

    static func light() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func medium() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func success() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}
