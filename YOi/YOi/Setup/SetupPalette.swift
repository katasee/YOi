import SwiftUI

private extension Color {
    init(rgb: UInt32) {
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255
        )
    }
}

enum SetupPalette {
    static let rose = Color(rgb: 0xF28AA5)
    static let peach = Color(rgb: 0xF7B08A)
    static let lilac = Color(rgb: 0xD99BF0)
    static let glow = Color(rgb: 0x964E62)
    static let text = Color(rgb: 0xD2C9CF)
    static let caption = Color(rgb: 0xBDB4BB)

    static let accent = LinearGradient(
        stops: [
            .init(color: rose, location: 0),
            .init(color: peach, location: 0.55),
            .init(color: lilac, location: 1)
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let button = LinearGradient(
        stops: [
            .init(color: Color(rgb: 0x86495B), location: 0),
            .init(color: Color(rgb: 0x6B3442), location: 0.46),
            .init(color: Color(rgb: 0x5F2D3A), location: 0.72),
            .init(color: Color(rgb: 0x733B4A), location: 1)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let card = LinearGradient(
        colors: [Color(rgb: 0x2A242A), Color(rgb: 0x1F1A1F)],
        startPoint: .top,
        endPoint: .bottom
    )

    static let phoneFrame = LinearGradient(
        stops: [
            .init(color: Color(rgb: 0x8C7A83), location: 0),
            .init(color: Color(rgb: 0x3A3037), location: 0.22),
            .init(color: Color(rgb: 0x241D22), location: 0.6),
            .init(color: Color(rgb: 0x5A4B53), location: 1)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let bookingCard = tint(0x5B3140, 0x21171C)
    static let monthCard = tint(0x3D2D49, 0x1B151E)
    static let incomeCard = tint(0x4B3128, 0x1D1516)
    static let banner = LinearGradient(
        colors: [Color(rgb: 0x57464F), Color(rgb: 0x392F35)],
        startPoint: .top,
        endPoint: .bottom
    )
    static let incomeBar = LinearGradient(
        colors: [peach, rose],
        startPoint: .top,
        endPoint: .bottom
    )
    static let emptyDay = Color(rgb: 0x2A2230)
    static let pastIncomeBar = Color(rgb: 0x4A3B42)

    static let avatars = [
        avatar(0xC98A72, 0x6B3442),
        avatar(0xA06A86, 0x5B3550),
        avatar(0x8D6BA8, 0x4A3460),
        avatar(0xB5657C, 0x5F2D3A),
        avatar(0xC08A5E, 0x6A4230),
        avatar(0x7F6FB0, 0x3F3566),
        avatar(0xA8596F, 0x552838)
    ]

    private static func tint(_ top: UInt32, _ bottom: UInt32) -> LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(rgb: top), location: 0),
                .init(color: Color(rgb: bottom), location: 0.8)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private static func avatar(_ top: UInt32, _ bottom: UInt32) -> LinearGradient {
        LinearGradient(
            colors: [Color(rgb: top), Color(rgb: bottom)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
