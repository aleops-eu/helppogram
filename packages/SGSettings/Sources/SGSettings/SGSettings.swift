import Foundation
import SwiftSignalKit

public final class SGSettings {
    public static let shared = SGSettings()

    public enum Key: String, CaseIterable {
        case hidePhoneInSettings
        case showProfileId
        case showDC
        case showCreationDate
        case hideStories
        case warnOnStoriesOpen
        case hideReactions
        case secondsInMessages
        case confirmCalls
        case stickerSize
        case stickerTimestamp
        case sendLargePhotos
        case outgoingPhotoQuality
        case disableSendAsButton
        case hideChannelBottomButton
        case messageDoubleClickActionOutgoing
        case rememberLastFolder
        case lastFolders
        case hideAccountInNotifications
        case wideChannelPosts
        case contextShowJson
        case contextShowSaveToCloud
        case contextShowSelectFromUser
        case contextShowHideForwardName
        case translationBackend
        case quickTranslateButton
        case uploadSpeedBoost
        case downloadSpeedBoost
        case allChatsHidden
        case accountColorsSaturation
        case localSearchFallback
        case showSessionApiId
        case messageFilterKeywords
        case storiesEnabled
        case appIcon

        public var storageKey: String {
            return "sg_" + self.rawValue
        }
    }

    public enum TranslationBackend: String, CaseIterable {
        case telegram
        case gtranslate
    }

    public enum DownloadSpeedBoost: String, CaseIterable {
        case none
        case medium
        case maximum
    }

    public enum AppIcon: String, CaseIterable {
        case light
        case dark
    }

    public enum DoubleClickAction: String, CaseIterable {
        case `default`
        case edit
    }

    public static let defaultValues: [String: Any] = [
        Key.hidePhoneInSettings.storageKey: true,
        Key.showProfileId.storageKey: true,
        Key.showDC.storageKey: false,
        Key.showCreationDate.storageKey: true,
        Key.hideStories.storageKey: false,
        Key.warnOnStoriesOpen.storageKey: false,
        Key.hideReactions.storageKey: false,
        Key.secondsInMessages.storageKey: false,
        Key.confirmCalls.storageKey: true,
        Key.stickerSize.storageKey: 100,
        Key.stickerTimestamp.storageKey: true,
        Key.sendLargePhotos.storageKey: false,
        Key.outgoingPhotoQuality.storageKey: 75,
        Key.disableSendAsButton.storageKey: false,
        Key.hideChannelBottomButton.storageKey: false,
        Key.messageDoubleClickActionOutgoing.storageKey: DoubleClickAction.default.rawValue,
        Key.rememberLastFolder.storageKey: false,
        Key.lastFolders.storageKey: [String: Int32](),
        Key.hideAccountInNotifications.storageKey: false,
        Key.wideChannelPosts.storageKey: false,
        Key.contextShowJson.storageKey: false,
        Key.contextShowSaveToCloud.storageKey: true,
        Key.contextShowSelectFromUser.storageKey: true,
        Key.contextShowHideForwardName.storageKey: true,
        Key.translationBackend.storageKey: TranslationBackend.gtranslate.rawValue,
        Key.quickTranslateButton.storageKey: false,
        Key.uploadSpeedBoost.storageKey: false,
        Key.downloadSpeedBoost.storageKey: DownloadSpeedBoost.none.rawValue,
        Key.allChatsHidden.storageKey: false,
        Key.accountColorsSaturation.storageKey: 100,
        Key.localSearchFallback.storageKey: true,
        Key.showSessionApiId.storageKey: true,
        Key.messageFilterKeywords.storageKey: [String](),
        Key.storiesEnabled.storageKey: false,
        Key.appIcon.storageKey: AppIcon.light.rawValue,
    ]

    private let defaults: UserDefaults
    private let changesPipe = ValuePipe<Key>()
    private let revisionPromise = ValuePromise<Int>(0, ignoreRepeated: false)
    private var revision: Int = 0

    private init() {
        self.defaults = UserDefaults.standard
        self.defaults.register(defaults: SGSettings.defaultValues)
    }

    public var changes: Signal<Key, NoError> {
        return self.changesPipe.signal()
    }

    public var updated: Signal<Int, NoError> {
        return self.revisionPromise.get()
    }

    private func notify(_ key: Key) {
        self.changesPipe.putNext(key)
        self.revision += 1
        self.revisionPromise.set(self.revision)
    }

    public func bool(_ key: Key) -> Bool {
        return self.defaults.bool(forKey: key.storageKey)
    }

    public func setBool(_ key: Key, _ value: Bool) {
        self.defaults.set(value, forKey: key.storageKey)
        self.notify(key)
    }

    public func int(_ key: Key) -> Int32 {
        return Int32(clamping: self.defaults.integer(forKey: key.storageKey))
    }

    public func setInt(_ key: Key, _ value: Int32) {
        self.defaults.set(Int(value), forKey: key.storageKey)
        self.notify(key)
    }

    public func string(_ key: Key) -> String {
        return self.defaults.string(forKey: key.storageKey) ?? ""
    }

    public func setString(_ key: Key, _ value: String) {
        self.defaults.set(value, forKey: key.storageKey)
        self.notify(key)
    }

    public var hidePhoneInSettings: Bool {
        get { return self.bool(.hidePhoneInSettings) }
        set { self.setBool(.hidePhoneInSettings, newValue) }
    }

    public var showProfileId: Bool {
        get { return self.bool(.showProfileId) }
        set { self.setBool(.showProfileId, newValue) }
    }

    public var showDC: Bool {
        get { return self.bool(.showDC) }
        set { self.setBool(.showDC, newValue) }
    }

    public var showCreationDate: Bool {
        get { return self.bool(.showCreationDate) }
        set { self.setBool(.showCreationDate, newValue) }
    }

    public var storiesEnabled: Bool {
        get { return self.bool(.storiesEnabled) }
        set { self.setBool(.storiesEnabled, newValue) }
    }

    public var hideStories: Bool {
        return !self.storiesEnabled
    }

    public var appIcon: AppIcon {
        get { return AppIcon(rawValue: self.string(.appIcon)) ?? .light }
        set { self.setString(.appIcon, newValue.rawValue) }
    }

    public var warnOnStoriesOpen: Bool {
        get { return self.bool(.warnOnStoriesOpen) }
        set { self.setBool(.warnOnStoriesOpen, newValue) }
    }

    public var hideReactions: Bool {
        get { return self.bool(.hideReactions) }
        set { self.setBool(.hideReactions, newValue) }
    }

    public var secondsInMessages: Bool {
        get { return self.bool(.secondsInMessages) }
        set { self.setBool(.secondsInMessages, newValue) }
    }

    public var confirmCalls: Bool {
        get { return self.bool(.confirmCalls) }
        set { self.setBool(.confirmCalls, newValue) }
    }

    public var stickerSize: Int32 {
        get { return max(50, min(100, self.int(.stickerSize))) }
        set { self.setInt(.stickerSize, newValue) }
    }

    public var stickerScale: CGFloat {
        return CGFloat(self.stickerSize) / 100.0
    }

    public var stickerTimestamp: Bool {
        get { return self.bool(.stickerTimestamp) }
        set { self.setBool(.stickerTimestamp, newValue) }
    }

    public var sendLargePhotos: Bool {
        get { return self.bool(.sendLargePhotos) }
        set { self.setBool(.sendLargePhotos, newValue) }
    }

    public var outgoingPhotoQuality: Int32 {
        get { return max(10, min(100, self.int(.outgoingPhotoQuality))) }
        set { self.setInt(.outgoingPhotoQuality, newValue) }
    }

    public var outgoingPhotoCompression: CGFloat {
        return CGFloat(self.outgoingPhotoQuality) / 100.0
    }

    public var outgoingPhotoMaxSide: CGFloat {
        return self.sendLargePhotos ? 2560.0 : 1280.0
    }

    public var disableSendAsButton: Bool {
        get { return self.bool(.disableSendAsButton) }
        set { self.setBool(.disableSendAsButton, newValue) }
    }

    public var hideChannelBottomButton: Bool {
        get { return self.bool(.hideChannelBottomButton) }
        set { self.setBool(.hideChannelBottomButton, newValue) }
    }

    public var messageDoubleClickActionOutgoing: DoubleClickAction {
        get { return DoubleClickAction(rawValue: self.string(.messageDoubleClickActionOutgoing)) ?? .default }
        set { self.setString(.messageDoubleClickActionOutgoing, newValue.rawValue) }
    }

    public var rememberLastFolder: Bool {
        get { return self.bool(.rememberLastFolder) }
        set { self.setBool(.rememberLastFolder, newValue) }
    }

    public func lastFolder(accountId: String) -> Int32? {
        let dict = self.defaults.dictionary(forKey: Key.lastFolders.storageKey) as? [String: Int32]
        return dict?[accountId]
    }

    public func setLastFolder(accountId: String, folderId: Int32?) {
        var dict = (self.defaults.dictionary(forKey: Key.lastFolders.storageKey) as? [String: Int32]) ?? [:]
        dict[accountId] = folderId
        self.defaults.set(dict, forKey: Key.lastFolders.storageKey)
    }

    public var hideAccountInNotifications: Bool {
        get { return self.bool(.hideAccountInNotifications) }
        set { self.setBool(.hideAccountInNotifications, newValue) }
    }

    public var wideChannelPosts: Bool {
        get { return self.bool(.wideChannelPosts) }
        set { self.setBool(.wideChannelPosts, newValue) }
    }

    public var contextShowJson: Bool {
        get { return self.bool(.contextShowJson) }
        set { self.setBool(.contextShowJson, newValue) }
    }

    public var contextShowSaveToCloud: Bool {
        get { return self.bool(.contextShowSaveToCloud) }
        set { self.setBool(.contextShowSaveToCloud, newValue) }
    }

    public var contextShowSelectFromUser: Bool {
        get { return self.bool(.contextShowSelectFromUser) }
        set { self.setBool(.contextShowSelectFromUser, newValue) }
    }

    public var contextShowHideForwardName: Bool {
        get { return self.bool(.contextShowHideForwardName) }
        set { self.setBool(.contextShowHideForwardName, newValue) }
    }

    public var translationBackend: TranslationBackend {
        get { return TranslationBackend(rawValue: self.string(.translationBackend)) ?? .gtranslate }
        set { self.setString(.translationBackend, newValue.rawValue) }
    }

    public var quickTranslateButton: Bool {
        get { return self.bool(.quickTranslateButton) }
        set { self.setBool(.quickTranslateButton, newValue) }
    }

    public var uploadSpeedBoost: Bool {
        get { return self.bool(.uploadSpeedBoost) }
        set { self.setBool(.uploadSpeedBoost, newValue) }
    }

    public var downloadSpeedBoost: DownloadSpeedBoost {
        get { return DownloadSpeedBoost(rawValue: self.string(.downloadSpeedBoost)) ?? .none }
        set { self.setString(.downloadSpeedBoost, newValue.rawValue) }
    }

    public var allChatsHidden: Bool {
        get { return self.bool(.allChatsHidden) }
        set { self.setBool(.allChatsHidden, newValue) }
    }

    public var accountColorsSaturation: Int32 {
        get { return max(0, min(100, self.int(.accountColorsSaturation))) }
        set { self.setInt(.accountColorsSaturation, newValue) }
    }

    public var localSearchFallback: Bool {
        get { return self.bool(.localSearchFallback) }
        set { self.setBool(.localSearchFallback, newValue) }
    }

    public var showSessionApiId: Bool {
        get { return self.bool(.showSessionApiId) }
        set { self.setBool(.showSessionApiId, newValue) }
    }

    public var messageFilterKeywords: [String] {
        get { return (self.defaults.stringArray(forKey: Key.messageFilterKeywords.storageKey) ?? []).filter { !$0.isEmpty } }
        set {
            self.defaults.set(newValue.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }, forKey: Key.messageFilterKeywords.storageKey)
            self.notify(.messageFilterKeywords)
        }
    }

    public func messageMatchesFilter(_ text: String) -> Bool {
        let keywords = self.messageFilterKeywords
        if keywords.isEmpty || text.isEmpty {
            return false
        }
        let lowercased = text.lowercased()
        for keyword in keywords {
            if lowercased.contains(keyword.lowercased()) {
                return true
            }
        }
        return false
    }
}
