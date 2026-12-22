import SwiftUI

// Цвета — близко к Android-версии (зелёная тема Material).
// Свой цвет для светлой и тёмной темы, как в Material у Android-версии.
private func adaptive(_ light: (CGFloat, CGFloat, CGFloat), _ dark: (CGFloat, CGFloat, CGFloat)) -> Color {
    Color(UIColor { t in
        let c = t.userInterfaceStyle == .dark ? dark : light
        return UIColor(red: c.0, green: c.1, blue: c.2, alpha: 1)
    })
}

extension Color {
    static let delaPrimary = adaptive((0.04, 0.40, 0.33), (0.51, 0.84, 0.74))
    static let delaContainer = adaptive((0.80, 0.91, 0.87), (0.12, 0.27, 0.23))
    static let delaError = Color(red: 0.73, green: 0.10, blue: 0.10)
    static let delaSurface = Color(.secondarySystemBackground)
}

func sphereColor(_ sphere: String) -> Color {
    switch sphere {
    case "Дом": return Color(red: 0.96, green: 0.75, blue: 0.20)
    case "Работа": return Color(red: 0.25, green: 0.32, blue: 0.71)
    case "Здоровье": return Color(red: 0.20, green: 0.66, blue: 0.47)
    case "Личное": return Color(red: 0.62, green: 0.55, blue: 0.85)
    case "От мужа", "От жены": return Color(red: 0.90, green: 0.45, blue: 0.45)
    default: return .gray
    }
}

func ruDate(_ ymd: String, today: String) -> String {
    let p = DateFormatter(); p.locale = Locale(identifier: "en_US_POSIX"); p.dateFormat = "yyyy-MM-dd"
    guard let d = p.date(from: ymd) else { return ymd }
    let f = DateFormatter(); f.locale = Locale(identifier: "ru_RU"); f.dateFormat = "d MMM"
    return f.string(from: d)
}

func fullDate(_ ymd: String) -> String {
    let p = DateFormatter(); p.locale = Locale(identifier: "en_US_POSIX"); p.dateFormat = "yyyy-MM-dd"
    guard let d = p.date(from: ymd) else { return ymd }
    let f = DateFormatter(); f.locale = Locale(identifier: "ru_RU"); f.dateFormat = "EE, d MMMM"
    return f.string(from: d)
}
