import Foundation
import Cocoa
import TelegramCore
import Postbox
import TelegramUtils
import SGSettings

let sgChatDateFormatterWithSeconds: DateFormatter = {
    let dateFormatter = DateFormatter()
    dateFormatter.timeStyle = .medium
    dateFormatter.dateStyle = .none
    dateFormatter.timeZone = NSTimeZone.local
    return dateFormatter
}()

func sgChatDateFormatter() -> DateFormatter {
    return SGSettings.shared.secondsInMessages ? sgChatDateFormatterWithSeconds : DateSelectorUtil.chatDateFormatter
}

func sgIsSticker(_ media: Media?) -> Bool {
    guard let file = media as? TelegramMediaFile else {
        return false
    }
    if file.isCustomEmoji {
        return false
    }
    return file.isAnimatedSticker || file.isStaticSticker || file.isVideoSticker
}

func sgHidesTimestamp(_ message: Message) -> Bool {
    if SGSettings.shared.stickerTimestamp {
        return false
    }
    return sgIsSticker(message.media.first)
}

func sgScaledStickerSize(_ size: NSSize, media: Media) -> NSSize {
    let scale = SGSettings.shared.stickerScale
    if scale >= 1.0 || !sgIsSticker(media) {
        return size
    }
    return NSMakeSize(floor(size.width * scale), floor(size.height * scale))
}

func sgIsWideChannelPost(_ peer: Peer?) -> Bool {
    guard SGSettings.shared.wideChannelPosts, let channel = peer as? TelegramChannel else {
        return false
    }
    if case .broadcast = channel.info {
        return true
    }
    return false
}
