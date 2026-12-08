# Changelog

All notable changes to WhoDat are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/);
releases are `vX.Y.Z` git tags.

<!--
Cutting a release: run the Release workflow and choose the patch/minor/major
bump, or enter an exact version override. It calculates vX.Y.Z from the
highest existing semver tag, renames [Unreleased] to [X.Y.Z] - <date>, opens
a fresh [Unreleased] on top, commits, tags vX.Y.Z, and attaches this section
to the GitHub release notes.
-->

## [Unreleased]

## [0.7.0] - 2026-12-08

### Added

- The Release workflow can calculate the next version itself — choose a
  patch/minor/major bump or enter an exact version override
- Image previews can be zoomed — mouse wheel or pinch zooms around the
  pointer, dragging pans, double-click toggles 2×/fit, and the viewer
  has zoom controls plus +/- and 0 keyboard shortcuts

### Fixed

- Follow the DMS directory rename (`DankMaterialShell` → `dms`): the
  palette and session paths resolve `~/.cache/dms` /
  `~/.local/state/dms` first with a fallback to the legacy names, and
  the theme watcher covers every existing variant so wallpaper/scheme
  changes keep re-applying on both old and new installs

## [0.6.1] - 2026-12-02

### Added

- In-chat message search — the search strip filters the current
  conversation as you type, reports "n of m" matches, and the
  previous/next buttons jump through matching messages, paging history
  until the row loads
- Reactions are no longer limited to the quick strip — its plus action
  opens the full searchable emoji picker, positioned inside the
  transcript view

### Changed

- Header icon buttons are flat glyphs; the `secondaryContainer` tonal
  disc is reserved for the close buttons, matching the standard header
  button style
- The application ID moved from `io.github.frontyard.whodat` to
  `co.frontyard.whodat` (desktop file, AppStream id, `StartupWMClass`,
  icon name); launcher pins and compositor window rules matching the
  old id need re-pinning/updating

### Fixed

- Text no longer uses the emoji font as its primary family when the
  platform theme only reports a style family — Qt's resolved concrete
  font stays primary and Noto Color Emoji remains just the emoji
  fallback

## [0.6.0] - 2026-11-29

### Added

- The app now returns memory to the OS while it sits inactive — 90 s
  after the window loses focus (hidden to tray or just unfocused) it
  trims the QML component cache, collects JS garbage, calls
  `malloc_trim(0)` and frees the Go heap, repeating every 10 min while
  the window stays inactive; sweeps are skipped during live calls so a
  GC pause can't jitter the media pipelines
- A close button now sits at the top right — at the end of the chat
  header row, and floating in the empty state so a chat doesn't have to
  be open; it honors the close-to-tray preference like the window
  manager button
- Header icon buttons get a tonal disc background (the
  `secondaryContainer` tone) so they read as buttons at rest instead of
  floating glyphs

### Fixed

- All hover visuals ("trail" on contacts, menus, buttons) disappeared
  under `QT_QPA_PLATFORMTHEME=qt6ct` — qt6ct reports
  `useHoverEffects=false`, which Qt Quick honors globally; the app now
  forces hover effects on at startup since they're core UX on a desktop
  chat app
- The Arch package now requires `gst-plugins-base` — it ships the
  actual pipeline elements (`audioconvert`, `opusdec`, `decodebin`,
  `appsrc`) calls and media playback need; `base-libs` alone left them
  missing on minimal installs
- `qt6ct` was dropped from the recommended packages everywhere — it only
  activates via `QT_QPA_PLATFORMTHEME=qt6ct` anyway, and on Fedora it
  also drags in ~95 MiB of KDE Frameworks packages (`kf6-*`,
  `breeze-icon-theme`) via its KIconThemes linkage; on Fedora ≥ 44
  desktop theming comes built into `qt6-qtbase-gui` (install `qt6ct` by
  hand if you use it)

## [0.5.1] - 2026-11-22

### Fixed

- `make i18n` no longer corrupts non-ASCII strings — the extractor
  parsed `\uXXXX` escapes as 32-bit values, mangling characters in the
  generated catalogs

## [0.5.0] - 2026-11-18

### Fixed

- The .deb is accepted by dpkg again — the packaging declared
  Installed-Size on top of the field nfpm already emits, and the
  duplicate made dpkg reject the package

## [0.4.0] - 2026-11-17

### Added

- Interface translations — a Language picker in Settings lists the
  system default plus every shipped translation (English is an
  explicit option too), shows the language actually in effect, and
  applies on restart; Go-side strings (toasts, tray menu, errors) now
  go through the same catalog as QML strings

## [0.3.0] - 2026-11-16

### Added

- Hovering a message now shows a quick-action pill — react, reply,
  forward, edit (own text messages) and a ⋮ overflow that opens the
  full context menu — instead of only the react button, in both
  bubble and flat chat styles; the pill floats beside the bubble and
  clamps to the window edge when the gutter is too narrow
- The sidebar collapses to give the chat more room — it folds itself
  below a 700px window and springs back when widened, while the
  hamburger toggle collapses/expands it manually at any size and a
  manual collapse survives resizes; minimum window width drops from
  720 to 500px
- Context menus and popups share one styled base (WdPopup/WdMenu)
  instead of per-site ad-hoc styling

## [0.2.1] - 2026-11-15

### Fixed

- Desktop notifications render `@mentions` as `"@Name"` instead of the raw
  `"@<digits>"` id — the body now goes through the same mention
  resolution as the chat list and reply dialog
- Backend jargon no longer reaches toasts — a shared error mapper
  rewrites connection failures at the bridge and every direct-toast
  path (media, calls, auth, chat actions), so a dead socket reads
  "not connected", "context deadline exceeded" reads "timed out —
  check your connection", dial/refused/reset errors read "can't
  reach the server — check your connection", and an unpaired
  session reads "session expired — link the device again"; the raw
  error is still logged for debugging
- Clicking another app's desktop notification no longer pops the
  window up — Qt's tray backend reports every ActionInvoked on the
  session bus as messageClicked without checking which notification
  it belongs to, so the handler now only fires while a fallback
  balloon we actually showed is pending
- Notification click-to-open only trusts ActionInvoked signals from
  the current owner of org.freedesktop.Notifications and drops
  stored notification ids when the daemon restarts — a fresh daemon
  reuses ids that could collide with other apps' notifications

## [0.2.0] - 2026-11-11

### Added

- Video and GIF bubbles show the sender-provided first frame as a
  poster while the attachment downloads — the thumbnail ships inside
  the message, and rows converted before this version extract it from
  the stored proto on first view; media cards cap at 320px wide and
  video cards size to the wire aspect ratio
- Left, removed or deleted groups keep their transcript but go
  read-only — "You can't send messages to this group" replaces the
  composer, member actions swap for Delete chat, and system markers
  record "You left" / "You were removed" / "You joined" / "You were
  added" / "This group was deleted" (mirrored from other devices via
  group notifications)

### Fixed

- Typing indicator no longer gets stuck on — the peer's "stopped
  typing" stanza is unreliable, so the header label now expires 15s
  after the last composing event and clears immediately when that
  sender's message lands; in groups, a different member's
  pause/message no longer hides the active typist
- Mentions in LID-mode groups no longer mint a phantom phone-number
  JID — picked members go on the wire in the group's addressing mode
  and hand-typed `"@digits"` resolve through the LID map, so receiving
  clients stopped rendering `"@Unknown"`
- Revoking or deleting a message now also removes its staged
  video-poster thumbnail instead of leaving it in the media dir
- Video player transport buttons use real icons instead of text
  glyphs

## [0.1.0] - 2026-11-11

Initial release.

### Added

- WhatsApp-only messenger — companion device on the multidevice
  protocol (hypermeow/whatsmeow): QR code or phone-number pairing,
  end-to-end encrypted, nothing proxied through third parties
- Multiple WhatsApp accounts through a pluggable backend registry —
  account list with live connection state, per-account log out, and
  per-account settings (linked devices, privacy, QR code)
- 1:1 and group chats — text, replies/quotes, emoji reactions
  (re-tap to remove), edit, delete, forward; delivery and read
  receipts, typing indicators, presence
- Full message history synced into a local SQLite database; browse
  offline
- Media: photos, video, audio, documents, stickers and polls with
  inline previews, built-in viewer/player and configurable
  auto-download
- Voice messages — record from the mic, waveform preview, sent as
  PTT opus
- Voice and video calls, 1:1 and group (experimental; meowcaller +
  GStreamer)
- Contacts and groups: contact list, new-chat picker, group info and
  admin UI, block, security-code verification, disappearing-message
  timers
- Starred messages with jump-to
- `@mentions` in group chats — the composer offers a member picker and
  sends real WhatsApp mentions (MentionedJID with LID/PN
  counterparts); received `"@<digits>"` tokens render as `"@Name"`
- Per-chat composer drafts — switching chats stashes the in-progress
  text, cursor, quoted/edit state and mentions, and restores them on
  return
- "Forwarded" marker on message rows
- Link previews — incoming cards render title, description, site and
  thumbnail (persisted locally, follow edits/deletes, open
  externally); outgoing texts fetch the link's Open Graph data
  sender-side and attach an ExtendedTextMessage, with private and
  loopback targets excluded
- Per-chat encryption indicator — a lock glyph beside the chat title
  for end-to-end encrypted chats (every WhatsApp chat except
  newsletters)
- Clear (×) button on the chat-search fields
- Native Qt6/QML interface in Material 3 style
- Live Material-You theming from DankMaterialShell (`dms-colors.json`,
  re-applies on wallpaper/scheme changes) with Qt-palette and built-in
  fallbacks on other desktops; system/light/dark
- Desktop integration: notifications, system tray
  (StatusNotifierItem), unread badge, autostart, close-to-tray
- `~/.local/state/whodat/status.json` — unread/focused-chat state
  for shell plugins (DMS widgets, waybar, …)
- Local-only storage under XDG dirs; logging out erases all local
  data (messages, media, avatars, session keys), including on remote
  unlink
- Packages: `.deb`, `.rpm`, Arch `.pkg.tar.zst`, and a self-contained
  AppImage (Qt6/QML bundled)
