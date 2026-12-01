import Foundation
import TelegramCore
import Postbox
import InAppSettings
import SGSettings

func sgShowPeerIdRow() -> Bool {
    return FastSettings.canViewPeerId || SGSettings.shared.showDC
}

func sgPeerIdRowText(_ peer: Peer, cachedData: CachedPeerData?) -> String {
    var components: [String] = []
    if FastSettings.canViewPeerId {
        let id = peer.id.id._internalGetInt64Value()
        if peer is TelegramChannel {
            components.append("-100\(id)")
        } else if peer is TelegramGroup {
            components.append("-\(id)")
        } else {
            components.append("\(id)")
        }
    }
    if SGSettings.shared.showDC {
        if let resource = peer.smallProfileImage?.resource as? CloudPeerPhotoSizeMediaResource {
            components.append("DC \(resource.datacenterId)")
        } else {
            components.append("DC ?")
        }
    }
    if SGSettings.shared.showCreationDate, let cachedUserData = cachedData as? CachedUserData, let registrationDate = cachedUserData.peerStatusSettings?.registrationDate, !registrationDate.isEmpty {
        components.append("\(sgLocalized("Profile.CreationDate")) \(registrationDate)")
    }
    return components.joined(separator: " · ")
}
