import AppKit
import SGSettings

public final class Dock {
    private static let iconQueue = DispatchQueue(label: "org.telegram.custom-app-icon", qos: .utility)
    private static var iconUpdate: DispatchWorkItem?
    private static var appliedPath: String?
    private static var hasAppliedIcon = false

    private static var isDarkTheme: Bool?

    private static var themeIcon: NSImage? {
        guard let isDarkTheme else {
            return nil
        }
        return NSImage(named: isDarkTheme ? "DockIconNight" : "DockIconDawn")
    }

    public static func applyHelppogramIcon() {
        setThemeAppIcon(dark: SGSettings.shared.appIcon == .dark)
    }

    public static func setThemeAppIcon(dark: Bool) {
        assert(Thread.isMainThread)
        guard isDarkTheme != dark else {
            return
        }
        isDarkTheme = dark
        if appliedPath == nil {
            NSApplication.shared.applicationIconImage = themeIcon
        }
    }

    public static func setCustomAppIcon(path: String?) {
        assert(Thread.isMainThread)

        if hasAppliedIcon && appliedPath == path {
            return
        }

        let image: NSImage?
        if let path {
            guard let customIcon = NSImage(contentsOfFile: path), customIcon.isValid else {
                return
            }
            image = customIcon
        } else {
            image = nil
        }

        let hadCustomIcon = appliedPath != nil
        NSApplication.shared.applicationIconImage = image ?? themeIcon
        appliedPath = path
        hasAppliedIcon = true

        if path == nil && !hadCustomIcon {
            return
        }

        iconUpdate?.cancel()
        let bundlePath = Bundle.main.bundlePath
        let persistentImage = image?.copy() as? NSImage
        let update = DispatchWorkItem {
            if !NSWorkspace.shared.setIcon(persistentImage, forFile: bundlePath, options: []) {
                NSLog("Failed to persist the custom application icon at %@", bundlePath)
            }
        }
        iconUpdate = update
        iconQueue.async(execute: update)
    }
}
