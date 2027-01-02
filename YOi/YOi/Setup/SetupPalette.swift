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
    static let onPeach = Color(rgb: 0x26130B)
    static let lilac = Color(rgb: 0xD99BF0)
    static let glow = Color(rgb: 0x964E62)
    static let text = Color(rgb: 0xD2C9CF)
    static let note = Color(rgb: 0xBDB4BB)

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

    static let importCard = LinearGradient(
        colors: [Color(rgb: 0x2A242A), Color(rgb: 0x1F1A1F)],
        startPoint: .top,
        endPoint: .bottom
    )
    static let editor = LinearGradient(
        colors: [Color(rgb: 0x33222A), Color(rgb: 0x1B1318)],
        startPoint: .topLeading,
        endPoint: .bottom
    )
    static let editorRing = rose.opacity(0.5)

    static let choice = Color(rgb: 0x3A333A)
    static let questionRing = peach.opacity(0.6)
    static let dash = Color(rgb: 0x6A5C68)
    static let tickRing = Color(rgb: 0x7A6F78)

    static let benefitCard = Color(rgb: 0x171216)
    static let benefitRaised = Color(rgb: 0x2A232A)
    static let bookingIcon = LinearGradient(
        colors: [rose, Color(rgb: 0xF4949F)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let incomeBar = LinearGradient(
        colors: [peach, rose],
        startPoint: .top,
        endPoint: .bottom
    )
    static let pastIncomeBar = Color(rgb: 0x352C34)
    static let avatarOutline = Color(rgb: 0x1C161A)

    static let monthDays = [
        Color(rgb: 0xEB9FD3),
        Color(rgb: 0xE69EDA),
        Color(rgb: 0xE29DE2),
        Color(rgb: 0xDD9CE9),
        lilac,
        Color(rgb: 0xD69AF0),
        Color(rgb: 0xD399F1),
        Color(rgb: 0xCF97F1),
        Color(rgb: 0xCC96F2)
    ]

    static let avatars = [
        avatar(0xC98A72, 0x6B3442),
        avatar(0xA06A86, 0x5B3550),
        avatar(0x8D6BA8, 0x4A3460),
        avatar(0xB5657C, 0x5F2D3A),
        avatar(0xC08A5E, 0x6A4230),
        avatar(0x7F6FB0, 0x3F3566),
        avatar(0xA8596F, 0x552838)
    ]

    private static func avatar(_ top: UInt32, _ bottom: UInt32) -> LinearGradient {
        LinearGradient(
            colors: [Color(rgb: top), Color(rgb: bottom)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
