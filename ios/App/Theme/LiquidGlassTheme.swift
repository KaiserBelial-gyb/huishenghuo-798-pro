import SwiftUI

enum GlassPalette {
    static let primaryText = Color(red: 16 / 255, green: 43 / 255, blue: 75 / 255)
    static let secondaryText = Color(red: 93 / 255, green: 116 / 255, blue: 144 / 255)
    static let accentBlue = Color(red: 24 / 255, green: 112 / 255, blue: 236 / 255)
    static let accentCyan = Color(red: 14 / 255, green: 165 / 255, blue: 233 / 255)
    static let cardShadow = Color(red: 26 / 255, green: 92 / 255, blue: 200 / 255).opacity(0.12)

    static func statusColor(_ status: String) -> Color {
        switch status {
        case "在线":
            return Color(red: 4 / 255, green: 135 / 255, blue: 94 / 255)
        case "蓝牙":
            return Color(red: 21 / 255, green: 101 / 255, blue: 200 / 255)
        case "运行中", "启动中":
            return Color(red: 199 / 255, green: 102 / 255, blue: 0 / 255)
        case "禁用":
            return Color(red: 196 / 255, green: 55 / 255, blue: 61 / 255)
        default:
            return Color(red: 107 / 255, green: 127 / 255, blue: 150 / 255)
        }
    }

    static func statusBackground(_ status: String) -> Color {
        statusColor(status).opacity(0.13)
    }
}

struct LiquidGlassBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 232 / 255, green: 244 / 255, blue: 255 / 255),
                    Color(red: 240 / 255, green: 248 / 255, blue: 255 / 255),
                    Color(red: 246 / 255, green: 251 / 255, blue: 255 / 255)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Color(red: 56 / 255, green: 162 / 255, blue: 255 / 255).opacity(0.18))
                .frame(width: 300, height: 300)
                .blur(radius: 65)
                .offset(x: -110, y: -240)
            Circle()
                .fill(Color(red: 34 / 255, green: 211 / 255, blue: 238 / 255).opacity(0.15))
                .frame(width: 260, height: 260)
                .blur(radius: 60)
                .offset(x: 130, y: -120)
            Circle()
                .fill(Color(red: 99 / 255, green: 155 / 255, blue: 255 / 255).opacity(0.12))
                .frame(width: 280, height: 280)
                .blur(radius: 70)
                .offset(x: 80, y: 260)
        }
        .ignoresSafeArea()
    }
}

struct LiquidGlassCard<Content: View>: View {
    var cornerRadius: CGFloat = 22
    var padding: CGFloat = 16
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.80),
                                    Color.white.opacity(0.58)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.95),
                                Color.white.opacity(0.38)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.1
                    )
            )
            .shadow(color: GlassPalette.cardShadow, radius: 14, x: 0, y: 7)
    }
}

struct GlassPressButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.965

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.65), value: configuration.isPressed)
    }
}
