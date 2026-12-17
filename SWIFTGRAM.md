# Swiftgram features for Telegram macOS

Branch `swiftgram-13.2` (based on `ec221d85`, macOS 13.2) in this repo and branch `swiftgram-mac` in `submodules/telegram-ios`.

## Setup

- macOS 13.2 pins `submodules/telegram-ios` to `24638bc69b`, which is public (`TelegramMessenger/Telegram-iOS`). Later macOS commits pin a private GitLab core and do not build against the public one; a port onto 13.3 is kept in `git stash`.
- App name Helppogram, bundle id `com.aleops.Helppogram`, team `J33Z27T8GK`; the Dock icon is chosen in Settings → Helppogram (light dawn by default, or night); Settings moved from the tab bar to a gear in the chat list header, and the tab bar hides when one tab is left; the Sparkle feed points nowhere so Telegram's updates are never installed. Instead the app checks the latest GitHub release at launch and every 6 hours and, when its build number (`HGBuild` in Info.plist, the release run number stamped by `sg_package.sh` from `HG_BUILD`) is newer, offers the release page at most once a day; local builds without `HGBuild` never check.
- Build: `sh scripts/sg_credentials.sh`, `bash scripts/configure_frameworks.sh` (needs Rust, Homebrew tools, Metal Toolchain), then `xcodebuild -workspace Telegram-Mac.xcworkspace -scheme Telegram -configuration Release -derivedDataPath ~/Downloads/telegram-macos-dd ARCHS=arm64 ONLY_ACTIVE_ARCH=YES CODE_SIGNING_ALLOWED=NO build`, then `NOTARY_PROFILE=notary scripts/sg_package.sh` (copies to `~/Downloads/Helppogram.app`, strips local symbols, signs with Developer ID using entitlements without `com.apple.developer.*` and `keychain-access-groups`, notarizes and staples, writes `Helppogram.zip`). Icons: `swiftc -O -o /tmp/sgicon scripts/sg_icon.swift && /tmp/sgicon .`.
- API credentials: `sh scripts/sg_credentials.sh` writes `packages/ApiCredentials/Sources/ApiCredentials/SGLocalCredentials.swift` (git-ignored) from `~/.config/telegram_app_credentials`. Run it before building.
- Settings: Settings → Swiftgram. Stored in `UserDefaults.standard` under `sg_*` keys (`packages/SGSettings`).

## Lite build (branch `swiftgram-lite`)

arm64 only, symbols stripped. Removed or disabled on top of `swiftgram-13.2`:

| Feature | How |
|---|---|
| TON wallet | `WalletUI` and `WalletContext` unlinked from the app; wallet hooks return no wallet, TON links show "wallet unavailable" |
| Share extension | `TelegramShare.appex` is no longer embedded |
| Telegram Passport | `PassportUI` and `TGPassportMRZ` unlinked; the settings row is gone, passport links show an alert |
| Stories | Off by default, switched by Settings → Helppogram → Stories (`sg_storiesEnabled`). When off the bar is hidden, preloading stops and opening a story shows a notice (`StoryModalController.Show*`) |
| Analytics | `Analytics` gets no engine; TelegramCore drops app log events unless `sg_telemetryEnabled` is set |
| Crash reports | `CrashReports` unlinked, no crash card in the chat list |
| Sparkle | `APP_STORE` is set for the app target only, so the updater code and Sparkle are out |
| PerfLab, NetworkLab | Both are `#if DEBUG` only, so they were never in Release; `NetworkLab` is unlinked |

`TranslateUI` stays: it is the translation window the Google Translate backend runs through.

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

## Releases (GitHub Actions)

- `upstream-sync` runs daily. When TelegramMessenger/telegram-macos has a newer `Merge branch 'release' (X.Y.Z)` than `helppogram/upstream-version`, it checks that the pinned Telegram-iOS core is public, merges upstream into `main`, checks that `scripts/helppogram-core.patch` still applies, bumps `helppogram/upstream-version` and calls `release`. A conflict or a non-public core opens an issue instead.
- `release` builds on `macos-26` with Xcode 26.3 (override the runner with the `HG_RUNNER` repository variable), signs with Developer ID, notarizes, and publishes `Helppogram-X.Y.Z.dmg` as release `vX.Y.Z-hg.N`. Run it by hand with `publish` off to get an unsigned build artifact.
- Secrets: `TG_API_ID`, `TG_API_HASH`, `MACOS_CERT_P12` (base64 of a Developer ID .p12; add `MACOS_CERT_P12_PASSWORD` if it has a password), `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64`.
