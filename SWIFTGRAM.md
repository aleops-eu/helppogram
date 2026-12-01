# Swiftgram features for Telegram macOS

Branch `swiftgram-13.2` (based on `ec221d85`, macOS 13.2) in this repo and branch `swiftgram-mac` in `submodules/telegram-ios`.

## Setup

- macOS 13.2 pins `submodules/telegram-ios` to `24638bc69b`, which is public (`TelegramMessenger/Telegram-iOS`). Later macOS commits pin a private GitLab core and do not build against the public one; a port onto 13.3 is kept in `git stash`.
- Bundle id `com.aleops.SwiftgramMac`, team `J33Z27T8GK`; the Sparkle feed points nowhere so Telegram's updates are never installed.
- Build: `sh scripts/sg_credentials.sh`, `bash scripts/configure_frameworks.sh` (needs Rust, Homebrew tools, Metal Toolchain), then `xcodebuild -workspace Telegram-Mac.xcworkspace -scheme Telegram -configuration Release CODE_SIGNING_ALLOWED=NO build`, then sign with Developer ID using entitlements without `com.apple.developer.*` and `keychain-access-groups`.
- API credentials: `sh scripts/sg_credentials.sh` writes `packages/ApiCredentials/Sources/ApiCredentials/SGLocalCredentials.swift` (git-ignored) from `~/.config/telegram_app_credentials`. Run it before building.
- Settings: Settings → Swiftgram. Stored in `UserDefaults.standard` under `sg_*` keys (`packages/SGSettings`).

## Ported

| Feature | Where |
|---|---|
| Settings screen | `SettingsUI/SwiftgramSettingsController.swift`, entry in `AccountViewController` |
| Hide phone in settings header | `SettingsUI/AccountInfoItem.swift` |
| Profile ID / data center / registration date | `PeerInfoUI/SGPeerInfoRows.swift` (+ existing `FastSettings.canViewPeerId`) |
| Hide stories | `ChatListUI/ChatListController.swift`, `PeersListController.swift` |
| Confirm before viewing stories | `StoriesUI/StoryModalController.swift` |
| Hide reactions | `ChatUI/ChatRowItem.swift` |
| Seconds in message time | `ChatUI/SGChatUtils.swift`, `ChatRowItem.swift` |
| Wide channel posts | `ChatUI/ChatRowItem.swift` (`blockWidth`) |
| Double-click own message to edit | `ChatUI/ChatRowView.swift` |
| Hide "Send As" button | `ChatUI/ChatInputView.swift` |
| Sticker size, hide sticker time | `ChatUI/ChatMediaItem.swift`, `ChatRowItem.swift` |
| Outgoing photo quality, large photos | `ChatHistoryModel/SenderController.swift` (+ existing `FastSettings.sendLargePhotos`) |
| Message menu: Save to Saved Messages, Forward without author, Select all from user, Quick translate, Show JSON | `ChatUI/SGMessageMenuItems.swift` |
| Google Translate without Premium (single, texts, whole chat) | core `Swiftgram/SGCoreTranslate.swift`, `TelegramEngineMessages.swift`; paywall bypass in `ChatHistoryModel/ChatLiveTranslateContext.swift` |
| Confirm calls | `CallsUI/PCallLaunch.swift` |
| Remember last folder | `ChatListUI/ChatListController.swift` |
| Hide "All Chats" folder | core `ChatListFiltering.swift` (restart) |
| Name color saturation (0% disables colors) | core `PeerUtils.swift`, `TelegramUtils/PeerColorExtensions.swift` |
| Upload / download speed boost | core `FetchV2.swift`, `MultipartUpload.swift` |
| Local message search fallback, find chat by numeric ID | core `TelegramEngineMessages.swift`, `SearchMessages.swift`, Postbox `SGPostboxLocalPeerSearch.swift` |
| Hide account in notifications | `Telegram-Mac/account/SharedNotificationManager.swift` |
| API ID in active sessions | `SessionsUI/SessionModalController.swift` |
| Hide incoming messages by keywords | `ChatHistoryModel/ChatHistoryEntry.swift` |

## Not ported

- iOS-only UI: tab bar, swipe actions, gallery camera, video notes camera, PiP swipe, telescope, New Year effects, input toolbar, app badge icons.
- Server-backed Swiftgram features: Pro / paywall / IAP, `SGAPI`, registration date service, web settings, content restriction overrides.
- Story stealth mode (Premium server feature).
- Channel bottom button, pull to next channel: no equivalent on macOS.
