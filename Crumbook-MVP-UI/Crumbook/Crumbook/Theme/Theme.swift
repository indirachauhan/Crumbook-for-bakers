import SwiftUI
import UIKit

/// One restrained palette for the whole app: a single plum accent on neutral system
/// backgrounds, muted status colors, and native iOS typography. Works in light and dark mode.
enum Theme {
    static let accent = Color(hex: "7A3E5D")      // Crumbook plum
    static let accentSoft = accent.opacity(0.10)

    static let success = Color(hex: "2E7D5B")
    static let warning = Color(hex: "B7791F")
    static let danger = Color(hex: "B03A48")
    static let info = Color(hex: "3B6EA8")
    static let teal = Color(hex: "2F7F86")
    static let indigo = Color(hex: "5A5AA6")
    static let neutral = Color(hex: "6B7280")

    static let background = Color(uiColor: .systemGroupedBackground)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)
    static let hairline = Color(uiColor: .separator).opacity(0.5)

    static let corner: CGFloat = 14
    static let spacing: CGFloat = 16
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r = Double((value >> 16) & 0xFF) / 255
        let g = Double((value >> 8) & 0xFF) / 255
        let b = Double(value & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

extension Double {
    var money: String { formatted(.currency(code: "USD")) }
}

extension Date {
    static func days(_ n: Int, hour: Int = 10, minute: Int = 0) -> Date {
        let cal = Calendar.current
        let base = cal.date(byAdding: .day, value: n, to: .now) ?? .now
        return cal.date(bySettingHour: hour, minute: minute, second: 0, of: base) ?? base
    }

    var shortDay: String { formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()) }
    var dayAndTime: String { formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day().hour().minute()) }
    var timeOnly: String { formatted(date: .omitted, time: .shortened) }
}
