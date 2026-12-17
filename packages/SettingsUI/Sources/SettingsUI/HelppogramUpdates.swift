import Cocoa
import TGUIKit
import AlertsUI
import SGSettings

public enum HelppogramUpdates {
    private static let releaseURL = URL(string: "https://api.github.com/repos/aleops-eu/helppogram/releases/latest")!
    private static let notifiedKey = "hg_updateNotified"
    private static let interval: TimeInterval = 6 * 60 * 60
    private static var timer: Timer?
    private static weak var window: Window?

    public static func start(window: Window) {
        self.window = window
        guard timer == nil, currentBuild != nil else {
            return
        }
        check()
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            check()
        }
    }

    private static var currentBuild: Int? {
        if let value = Bundle.main.object(forInfoDictionaryKey: "HGBuild") as? Int {
            return value
        }
        if let value = Bundle.main.object(forInfoDictionaryKey: "HGBuild") as? String {
            return Int(value)
        }
        return nil
    }

    private static func build(fromTag tag: String) -> Int? {
        guard let range = tag.range(of: "-hg.", options: .backwards) else {
            return nil
        }
        return Int(tag[range.upperBound...])
    }

    private static func check() {
        guard let current = currentBuild else {
            return
        }
        var request = URLRequest(url: releaseURL)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 30
        URLSession.shared.dataTask(with: request) { data, response, _ in
            guard let data = data, (response as? HTTPURLResponse)?.statusCode == 200,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let tag = json["tag_name"] as? String,
                  let latest = build(fromTag: tag), latest > current,
                  let page = (json["html_url"] as? String).flatMap(URL.init(string:)) else {
                return
            }
            let name = (json["name"] as? String) ?? tag
            DispatchQueue.main.async {
                notify(build: latest, name: name, page: page)
            }
        }.resume()
    }

    private static func notify(build: Int, name: String, page: URL) {
        let defaults = UserDefaults.standard
        let marker = "\(build)|\(Int(Date().timeIntervalSince1970 / 86400))"
        guard defaults.string(forKey: notifiedKey) != marker, let window = window else {
            return
        }
        defaults.set(marker, forKey: notifiedKey)
        verifyAlert(for: window, header: sgLocalized("Update.Title"), information: sgLocalized("Update.Text", name), ok: sgLocalized("Update.Open"), cancel: sgLocalized("Update.Later"), successHandler: { _ in
            NSWorkspace.shared.open(page)
        })
    }
}
