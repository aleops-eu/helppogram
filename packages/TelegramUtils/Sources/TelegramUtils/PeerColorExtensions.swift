import Cocoa
import TelegramCore
import TGUIKit
import TelegramTheme
import ColorPalette
import TelegramContext

public extension PeerColor {
    var nameColor: PeerNameColor? {
        switch self {
        case let .preset(value):
            return value
        default:
            return nil
        }
    }
    func nameColors(_ context: any AccountContextProtocol, isDark: Bool = theme.colors.isDark)-> PeerNameColors.Colors {
        return nameColors(context.peerNameColors, isDark: isDark)
    }
    func nameColors(_ colors: PeerNameColors, isDark: Bool = theme.colors.isDark)-> PeerNameColors.Colors {
        return sgApplyNameColorSaturation(self.sgRawNameColors(colors, isDark: isDark))
    }
    private func sgRawNameColors(_ colors: PeerNameColors, isDark: Bool)-> PeerNameColors.Colors {
        switch self {
        case let .preset(value):
            return colors.get(value)
        case let .collectible(value):
            let dark = value.darkColors?.map { NSColor($0) }
            let light = value.colors.map { NSColor($0) }
            if isDark {
                return .init(colors: dark ?? light) ?? .init(main: NSColor(value.accentColor))
            } else {
                return .init(colors: light) ?? .init(main: NSColor(value.accentColor))
            }
        }
    }
    func profileColors(_ context: any AccountContextProtocol)-> PeerNameColors.Colors {
        switch self {
        case let .preset(value):
            return context.peerNameColors.getProfile(value)
        case .collectible:
            return nameColors(context)
        }
    }

    func getUpdate(_ backgroundEmojiId: Int64?) -> UpdateNameColor {
        switch self {
        case let .preset(value):
            return .preset(color: value, backgroundEmojiId: backgroundEmojiId)
        case let .collectible(value):
            return .collectible(value)
        }
    }

    var collectibleId: Int64? {
        switch self {
        case .preset:
            return nil
        case let .collectible(value):
            return value.collectibleId
        }
    }
}

private func sgNameColorSaturation() -> CGFloat {
    guard let value = UserDefaults.standard.object(forKey: "sg_accountColorsSaturation") as? NSNumber else {
        return 1.0
    }
    return max(0.0, min(1.0, CGFloat(value.intValue) / 100.0))
}

private func sgDesaturate(_ color: NSColor, _ factor: CGFloat) -> NSColor {
    guard let rgb = color.usingColorSpace(.sRGB) else {
        return color
    }
    var hue: CGFloat = 0
    var saturation: CGFloat = 0
    var brightness: CGFloat = 0
    var alpha: CGFloat = 0
    rgb.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
    return NSColor(hue: hue, saturation: saturation * factor, brightness: brightness, alpha: alpha)
}

public func sgApplyNameColorSaturation(_ colors: PeerNameColors.Colors) -> PeerNameColors.Colors {
    let factor = sgNameColorSaturation()
    if factor >= 1.0 {
        return colors
    }
    return PeerNameColors.Colors(main: sgDesaturate(colors.main, factor), secondary: colors.secondary.map { sgDesaturate($0, factor) }, tertiary: colors.tertiary.map { sgDesaturate($0, factor) })
}
