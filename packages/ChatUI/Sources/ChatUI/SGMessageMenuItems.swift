import Foundation
import Cocoa
import TGUIKit
import TelegramCore
import Postbox
import SwiftSignalKit
import AlertsUI
import ChatHistoryModel
import LocalAnimations
import Localization
import TelegramContext
import TelegramUtils
import TelegramTheme
import SGSettings

func sgMessageMenuItems(message: Message, chatInteraction: ChatInteraction, protected: Bool, isService: Bool, selectedText: String?) -> [ContextMenuItem] {
    let context = chatInteraction.interactionContext
    let settings = SGSettings.shared
    var items: [ContextMenuItem] = []

    if isService || chatInteraction.isLogInteraction {
        return items
    }

    let isCloud = message.id.namespace == Namespaces.Message.Cloud

    if settings.contextShowSaveToCloud, !protected, isCloud, message.id.peerId != context.peerId {
        items.append(ContextMenuItem(sgLocalized("Context.SaveToCloud"), handler: {
            _ = Sender.forwardMessages(messageIds: [message.id], context: context, peerId: context.peerId, replyId: nil, threadId: nil).startStandalone()
            showModalText(for: context.window, text: sgLocalized("Context.SavedToCloud"))
        }, itemImage: MenuAnimation.menu_cloud.value))
    }

    if settings.contextShowHideForwardName, !protected, isCloud {
        items.append(ContextMenuItem(sgLocalized("Context.ForwardWithoutAuthor"), handler: {
            sgForwardWithoutAuthor(message: message, chatInteraction: chatInteraction)
        }, itemImage: MenuAnimation.menu_forward.value))
    }

    if settings.contextShowSelectFromUser, let authorId = message.author?.id, message.id.peerId.namespace != Namespaces.Peer.CloudUser {
        items.append(ContextMenuItem(sgLocalized("Context.SelectFromUser"), handler: {
            sgSelectAllFromUser(authorId: authorId, peerId: message.id.peerId, chatInteraction: chatInteraction)
        }, itemImage: MenuAnimation.menu_select_messages.value))
    }

    let text = selectedText ?? message.text
    if settings.quickTranslateButton, !text.isEmpty {
        items.append(ContextMenuItem(sgLocalized("Context.Translate"), handler: {
            sgQuickTranslate(text: text, context: context)
        }, itemImage: MenuAnimation.menu_translate.value))
    }

    if settings.contextShowJson {
        items.append(ContextMenuItem(sgLocalized("Context.ShowJson"), handler: {
            sgShowMessageJson(message)
        }, itemImage: MenuAnimation.menu_show_info.value))
    }

    return items
}

private func sgForwardWithoutAuthor(message: Message, chatInteraction: ChatInteraction) {
    chatInteraction.update({ current in
        return current.updatedInterfaceState { $0.withUpdatedHideSendersName(true, saveTempValue: false) }
    })
    chatInteraction.forwardMessages([message])
}

private func sgSelectAllFromUser(authorId: PeerId, peerId: PeerId, chatInteraction: ChatInteraction) {
    let context = chatInteraction.interactionContext
    let signal = context.account.postbox.transaction { transaction -> [MessageId] in
        var ids: [MessageId] = []
        transaction.withAllMessages(peerId: peerId, namespace: Namespaces.Message.Cloud, { message in
            if message.author?.id == authorId {
                ids.append(message.id)
            }
            return ids.count < 100
        })
        return ids
    }
    |> deliverOnMainQueue
    _ = signal.startStandalone(next: { ids in
        if ids.isEmpty {
            return
        }
        chatInteraction.update({ current in
            return current.withSelectionState().withUpdatedSelectedMessages(Set(ids))
        })
    })
}

private func sgQuickTranslate(text: String, context: any AccountContextProtocol) {
    let toLang = appAppearance.languageCode
    let signal = context.engine.messages.translate(text: text, toLang: toLang)
    |> deliverOnMainQueue
    _ = showModalProgress(signal: signal, for: context.window).startStandalone(next: { result in
        guard let result else {
            return
        }
        verifyAlert(for: context.window, header: sgLocalized("Context.Translate"), information: result.0, ok: strings().contextCopy, successHandler: { _ in
            copyToClipboard(result.0)
            showModalText(for: context.window, text: strings().contextAlertCopied)
        })
    }, error: { _ in
        showModalText(for: context.window, text: L10n.unknownError)
    })
}

private func sgJsonValue(_ value: Any, depth: Int) -> Any {
    if depth > 8 {
        return String(describing: type(of: value))
    }
    switch value {
    case let value as String:
        return value
    case let value as Bool:
        return value
    case let value as Int:
        return value
    case let value as Int32:
        return value
    case let value as Int64:
        return value
    case let value as UInt32:
        return value
    case let value as Double:
        return value
    case let value as Float:
        return value
    case let value as Data:
        return value.base64EncodedString()
    case let value as Date:
        return value.timeIntervalSince1970
    case let value as PeerId:
        return value.toInt64()
    case let value as MessageId:
        return ["peerId": value.peerId.toInt64(), "namespace": value.namespace, "id": value.id]
    case let value as MediaId:
        return ["namespace": value.namespace, "id": value.id]
    default:
        break
    }
    let mirror = Mirror(reflecting: value)
    switch mirror.displayStyle {
    case .optional:
        if let child = mirror.children.first {
            return sgJsonValue(child.value, depth: depth)
        }
        return NSNull()
    case .collection, .set:
        return mirror.children.map { sgJsonValue($0.value, depth: depth + 1) }
    case .dictionary:
        var result: [String: Any] = [:]
        for child in mirror.children {
            let pair = Mirror(reflecting: child.value).children.map { $0.value }
            if pair.count == 2 {
                result[String(describing: pair[0])] = sgJsonValue(pair[1], depth: depth + 1)
            }
        }
        return result
    case .enum:
        if mirror.children.isEmpty {
            return String(describing: value)
        }
        var result: [String: Any] = [:]
        for child in mirror.children {
            result[child.label ?? "value"] = sgJsonValue(child.value, depth: depth + 1)
        }
        return result
    default:
        var result: [String: Any] = ["@type": String(describing: type(of: value))]
        var current: Mirror? = mirror
        while let m = current {
            for child in m.children {
                guard let label = child.label else {
                    continue
                }
                if label == "peers" || label == "associatedMessages" || label == "associatedThreadInfo" {
                    continue
                }
                result[label] = sgJsonValue(child.value, depth: depth + 1)
            }
            current = m.superclassMirror
        }
        return result
    }
}

private func sgShowMessageJson(_ message: Message) {
    let object = sgJsonValue(message, depth: 0)
    guard JSONSerialization.isValidJSONObject(object), let data = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]) else {
        return
    }
    let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("message-\(message.id.peerId.toInt64())-\(message.id.id).json")
    do {
        try data.write(to: url)
        NSWorkspace.shared.open(url)
    } catch {
        copyToClipboard(String(data: data, encoding: .utf8) ?? "")
    }
}
