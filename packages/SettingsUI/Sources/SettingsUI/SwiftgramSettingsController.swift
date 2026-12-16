import Cocoa
import TGUIKit
import SwiftSignalKit
import TelegramCore
import Localization
import InputDataUI
import GeneralRows
import TelegramContext
import TelegramUtils
import TelegramTheme
import LocalAnimations
import SGSettings
import InAppSettings

private final class Arguments {
    let context: any AccountContextProtocol
    let toggle: (SGSettings.Key, Bool) -> Void
    let setInt: (SGSettings.Key, Int32) -> Void
    let setString: (SGSettings.Key, String) -> Void
    init(context: any AccountContextProtocol, toggle: @escaping (SGSettings.Key, Bool) -> Void, setInt: @escaping (SGSettings.Key, Int32) -> Void, setString: @escaping (SGSettings.Key, String) -> Void) {
        self.context = context
        self.toggle = toggle
        self.setInt = setInt
        self.setString = setString
    }
}

private struct State: Equatable {
    var revision: Int
}

private let _id_keywords = InputDataIdentifier("_id_sg_keywords")
private let _id_sticker_size = InputDataIdentifier("_id_sg_sticker_size")
private let _id_photo_quality = InputDataIdentifier("_id_sg_photo_quality")
private let _id_name_saturation = InputDataIdentifier("_id_sg_name_saturation")

private func _id_key(_ key: SGSettings.Key) -> InputDataIdentifier {
    return InputDataIdentifier("_id_sg_\(key.rawValue)")
}

private func entries(_ state: State, arguments: Arguments) -> [InputDataEntry] {
    var entries: [InputDataEntry] = []
    let settings = SGSettings.shared

    var sectionId: Int32 = 0
    var index: Int32 = 0

    func section() {
        entries.append(.sectionId(sectionId, type: .normal))
        sectionId += 1
    }

    func header(_ text: String) {
        entries.append(.desc(sectionId: sectionId, index: index, text: .plain(text), data: .init(color: theme.colors.listGrayText, viewType: .textTopItem)))
        index += 1
    }

    func footer(_ text: String) {
        entries.append(.desc(sectionId: sectionId, index: index, text: .plain(text), data: .init(color: theme.colors.listGrayText, viewType: .textBottomItem)))
        index += 1
    }

    func toggles(_ items: [(SGSettings.Key, String, Bool, Bool)], hasBefore: Bool = false, hasAfter: Bool = false) {
        for (i, item) in items.enumerated() {
            let (key, title, value, _) = item
            let isFirst = i == 0 && !hasBefore
            let isLast = i == items.count - 1 && !hasAfter
            let viewType: GeneralViewType
            if isFirst && isLast {
                viewType = .singleItem
            } else if isFirst {
                viewType = .firstItem
            } else if isLast {
                viewType = .lastItem
            } else {
                viewType = .innerItem
            }
            entries.append(.general(sectionId: sectionId, index: index, value: .none, error: nil, identifier: _id_key(key), data: .init(name: title, color: theme.colors.text, type: .switchable(value), viewType: viewType, action: {
                arguments.toggle(key, !value)
            })))
            index += 1
        }
    }

    func slider(_ identifier: InputDataIdentifier, key: SGSettings.Key, current: Int32, sizes: [Int32], viewType: GeneralViewType) {
        entries.append(.custom(sectionId: sectionId, index: index, value: .none, identifier: identifier, equatable: InputDataEquatable(current), comparable: nil, item: { initialSize, stableId in
            return SelectSizeRowItem(initialSize, stableId: stableId, current: current, sizes: sizes, hasMarkers: false, titles: sizes.map { "\($0)%" }, viewType: viewType, selectAction: { selected in
                arguments.setInt(key, sizes[selected])
            })
        }))
        index += 1
    }

    func selector<T: RawRepresentable>(_ key: SGSettings.Key, title: String, current: T, all: [T], titleFor: @escaping (T) -> String, viewType: GeneralViewType) where T.RawValue == String, T: Equatable {
        let items: [ContextMenuItem] = all.map { value in
            return ContextMenuItem(titleFor(value), handler: {
                arguments.setString(key, value.rawValue)
            }, itemImage: value == current ? MenuAnimation.menu_check_selected.value : nil)
        }
        entries.append(.general(sectionId: sectionId, index: index, value: .none, error: nil, identifier: _id_key(key), data: .init(name: title, color: theme.colors.text, type: .contextSelector(titleFor(current), items), viewType: viewType)))
        index += 1
    }

    section()
    header(sgLocalized("Settings.Section.Profiles"))
    toggles([
        (.showProfileId, sgLocalized("Settings.ShowProfileId"), FastSettings.canViewPeerId, false),
        (.showDC, sgLocalized("Settings.ShowDC"), settings.showDC, false),
        (.showCreationDate, sgLocalized("Settings.ShowCreationDate"), settings.showCreationDate, false),
        (.showSessionApiId, sgLocalized("Settings.ShowSessionApiId"), settings.showSessionApiId, false),
        (.confirmCalls, sgLocalized("Settings.ConfirmCalls"), settings.confirmCalls, false),
    ])
    footer(sgLocalized("Settings.ConfirmCalls.Notice"))

    section()
    header(sgLocalized("Settings.Section.Stories"))
    toggles(settings.storiesEnabled ? [
        (.storiesEnabled, sgLocalized("Settings.StoriesEnabled"), true, false),
        (.warnOnStoriesOpen, sgLocalized("Settings.WarnOnStoriesOpen"), settings.warnOnStoriesOpen, false),
    ] : [
        (.storiesEnabled, sgLocalized("Settings.StoriesEnabled"), false, false),
    ])
    footer(sgLocalized("Settings.StoriesEnabled.Notice"))

    section()
    header(sgLocalized("Settings.Section.AppIcon"))
    selector(.appIcon, title: sgLocalized("Settings.AppIcon"), current: settings.appIcon, all: SGSettings.AppIcon.allCases, titleFor: { sgLocalized("Settings.AppIcon.\($0.rawValue)") }, viewType: .singleItem)

    section()
    header(sgLocalized("Settings.Section.ChatList"))
    toggles([
        (.allChatsHidden, sgLocalized("Settings.AllChatsHidden"), settings.allChatsHidden, false),
        (.rememberLastFolder, sgLocalized("Settings.RememberLastFolder"), settings.rememberLastFolder, false),
    ])
    footer(sgLocalized("Settings.RememberLastFolder.Notice"))

    section()
    header(sgLocalized("Settings.Section.Chat"))
    toggles([
        (.hideReactions, sgLocalized("Settings.HideReactions"), settings.hideReactions, false),
        (.secondsInMessages, sgLocalized("Settings.SecondsInMessages"), settings.secondsInMessages, false),
        (.wideChannelPosts, sgLocalized("Settings.WideChannelPosts"), settings.wideChannelPosts, false),
        (.messageDoubleClickActionOutgoing, sgLocalized("Settings.DoubleClickToEdit"), settings.messageDoubleClickActionOutgoing == .edit, false),
        (.disableSendAsButton, sgLocalized("Settings.DisableSendAsButton"), !settings.disableSendAsButton, true),
    ])

    section()
    header(sgLocalized("Settings.Section.Stickers"))
    header(sgLocalized("Settings.StickerSize"))
    slider(_id_sticker_size, key: .stickerSize, current: settings.stickerSize, sizes: [50, 60, 70, 80, 90, 100], viewType: .firstItem)
    toggles([
        (.stickerTimestamp, sgLocalized("Settings.StickerTimestamp"), settings.stickerTimestamp, false),
    ], hasBefore: true)

    section()
    header(sgLocalized("Settings.Section.Photo"))
    header(sgLocalized("Settings.PhotoQuality"))
    slider(_id_photo_quality, key: .outgoingPhotoQuality, current: settings.outgoingPhotoQuality, sizes: [30, 40, 50, 60, 70, 75, 80, 90, 100], viewType: .singleItem)
    footer(sgLocalized("Settings.PhotoQuality.Notice"))
    section()
    toggles([
        (.sendLargePhotos, sgLocalized("Settings.SendLargePhotos"), FastSettings.sendLargePhotos, false),
    ])
    footer(sgLocalized("Settings.SendLargePhotos.Notice"))

    section()
    header(sgLocalized("Settings.Section.ContextMenu"))
    toggles([
        (.contextShowSaveToCloud, sgLocalized("Settings.ContextShowSaveToCloud"), settings.contextShowSaveToCloud, false),
        (.contextShowHideForwardName, sgLocalized("Settings.ContextShowHideForwardName"), settings.contextShowHideForwardName, false),
        (.contextShowSelectFromUser, sgLocalized("Settings.ContextShowSelectFromUser"), settings.contextShowSelectFromUser, false),
        (.contextShowJson, sgLocalized("Settings.ContextShowJson"), settings.contextShowJson, false),
    ])
    footer(sgLocalized("Settings.ContextMenu.Notice"))

    section()
    header(sgLocalized("Settings.Section.Translation"))
    selector(.translationBackend, title: sgLocalized("Settings.TranslationBackend"), current: settings.translationBackend, all: SGSettings.TranslationBackend.allCases, titleFor: { sgLocalized("Settings.TranslationBackend.\($0.rawValue)") }, viewType: .firstItem)
    toggles([
        (.quickTranslateButton, sgLocalized("Settings.QuickTranslateButton"), settings.quickTranslateButton, false),
    ], hasBefore: true)
    footer(sgLocalized("Settings.TranslationBackend.Notice"))

    section()
    header(sgLocalized("Settings.Section.Filter"))
    entries.append(.input(sectionId: sectionId, index: index, value: .string(settings.messageFilterKeywords.joined(separator: ", ")), error: nil, identifier: _id_keywords, mode: .plain, data: InputDataRowData(viewType: .singleItem), placeholder: nil, inputPlaceholder: sgLocalized("Settings.MessageFilter.Placeholder"), filter: { $0 }, limit: 1024))
    index += 1
    footer(sgLocalized("Settings.MessageFilter.Notice"))

    section()
    header(sgLocalized("Settings.AccountColorsSaturation"))
    slider(_id_name_saturation, key: .accountColorsSaturation, current: settings.accountColorsSaturation, sizes: [0, 25, 50, 75, 100], viewType: .singleItem)
    footer(sgLocalized("Settings.AccountColorsSaturation.Notice"))

    section()
    header(sgLocalized("Settings.Section.Network"))
    toggles([
        (.uploadSpeedBoost, sgLocalized("Settings.UploadSpeedBoost"), settings.uploadSpeedBoost, false),
    ], hasAfter: true)
    selector(.downloadSpeedBoost, title: sgLocalized("Settings.DownloadSpeedBoost"), current: settings.downloadSpeedBoost, all: SGSettings.DownloadSpeedBoost.allCases, titleFor: { sgLocalized("Settings.DownloadSpeedBoost.\($0.rawValue)") }, viewType: .lastItem)
    footer(sgLocalized("Settings.DownloadSpeedBoost.Notice"))
    section()
    toggles([
        (.localSearchFallback, sgLocalized("Settings.LocalSearchFallback"), settings.localSearchFallback, false),
    ])
    footer(sgLocalized("Settings.LocalSearchFallback.Notice"))

    section()
    header(sgLocalized("Settings.Section.Privacy"))
    toggles([
        (.hidePhoneInSettings, sgLocalized("Settings.HidePhoneInSettings"), settings.hidePhoneInSettings, false),
        (.hideAccountInNotifications, sgLocalized("Settings.HideAccountInNotifications"), settings.hideAccountInNotifications, false),
    ])
    footer(sgLocalized("Settings.HidePhoneInSettings.Notice"))

    section()

    return entries
}

public func SwiftgramSettingsController(context: any AccountContextProtocol) -> InputDataController {
    let actionsDisposable = DisposableSet()

    let initialState = State(revision: 0)

    let statePromise = ValuePromise(initialState, ignoreRepeated: true)
    let stateValue = Atomic(value: initialState)
    let updateState: ((State) -> State) -> Void = { f in
        statePromise.set(stateValue.modify(f))
    }

    var getController: (() -> ViewController?)? = nil

    var window: Window {
        get {
            return bestWindow(context, getController?())
        }
    }

    let restartRequiredKeys: Set<SGSettings.Key> = [.allChatsHidden, .accountColorsSaturation]

    let applied: (SGSettings.Key) -> Void = { key in
        updateState { current in
            var current = current
            current.revision += 1
            return current
        }
        if restartRequiredKeys.contains(key) {
            showModalText(for: window, text: sgLocalized("Settings.RestartRequired"))
        }
    }

    let arguments = Arguments(context: context, toggle: { key, value in
        let settings = SGSettings.shared
        switch key {
        case .showProfileId:
            FastSettings.canViewPeerId = value
        case .sendLargePhotos:
            FastSettings.sendLargePhotos(value)
        case .messageDoubleClickActionOutgoing:
            settings.messageDoubleClickActionOutgoing = value ? .edit : .default
        case .disableSendAsButton:
            settings.setBool(key, !value)
        default:
            settings.setBool(key, value)
        }
        applied(key)
    }, setInt: { key, value in
        SGSettings.shared.setInt(key, value)
        applied(key)
    }, setString: { key, value in
        SGSettings.shared.setString(key, value)
        if key == .appIcon {
            Dock.applyHelppogramIcon()
        }
        applied(key)
    })

    let signal = statePromise.get() |> deliverOnPrepareQueue |> map { state in
        return InputDataSignalValue(entries: entries(state, arguments: arguments))
    }

    let controller = InputDataController(dataSignal: signal, title: sgLocalized("Settings.Title"), updateDatas: { data in
        if let text = data[_id_keywords]?.stringValue {
            SGSettings.shared.messageFilterKeywords = text.components(separatedBy: ",")
        }
        return .none
    }, hasDone: false)

    getController = { [weak controller] in
        return controller
    }

    controller.onDeinit = {
        actionsDisposable.dispose()
    }

    return controller
}
