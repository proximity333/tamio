# Changelog

All notable changes to Tamio are documented in this file. The format is based
on [Keep a Changelog](https://keepachangelog.com); versions follow semver.
Each release's notes come from its section here: on the GitHub release, and in
the update window that offers it. A tag with no section here is not built.

Write new entries under **Unreleased**, as **Added**, **Changed**, **Fixed** or
**Removed**, each item opening with a bold phrase that says what changed for
the user. To release, rename that heading to the version and date
(`## [0.2.0] - 2026-11-02`), set `MARKETING_VERSION` to match, and tag
`v0.2.0`.

## [Unreleased]

## [0.3.8] - 2026-12-31

### Fixed
- **MCP activity fills the Settings pane.** The activity list and every entry now span the full width of the card, instead of collapsing into a narrow column on the right; summaries, commands and metadata stay readable with only the timestamp at the right edge.

## [0.3.7] - 2026-12-31

### Fixed
- **MCP activity no longer bogs down Tamio as the log grows.** Activity writes happen off the main thread and coalesce while agents are busy, synced entries merge in one pass, and the Settings › MCP activity list updates in place with long commands and task steps collapsed until clicked.
- **MCP activity rows line up across the page.** Each entry now fills the available width, with its command or detail and metadata left-aligned under the summary and only the time at the right edge.

## [0.3.6] - 2026-12-15

### Removed
- **The in-app AI assistant is gone.** The Assistant page, its conversations, model providers and ops skills were removed; what it had stored — chats, attachments and the API keys in the Keychain — is deleted on the first launch after the update. Agents work on your servers through the MCP server, whose approvals and activity stay in Settings › MCP.

## [0.3.5] - 2026-12-14

### Fixed
- **The Files page opens with both panes the same width.** Entering Files from a server's tool switcher left the remote pane squeezed to the width of its columns, with almost all of the window given to the local one; the divider now starts in the middle, and the panes keep their share as the window grows.

## [0.3.4] - 2026-12-10

### Added
- **Menu bar icon and Dock-free background residency on macOS.** Tamio now shows a persistent icon in the macOS menu bar with quick access to Open Tamio, New Local Terminal, active Sessions, Servers, Settings, and Quit Tamio. Closing the main window hides Tamio from the Dock while keeping open terminals, port forwards, and the MCP server running in the background; reopening from the menu bar restores the window and Dock icon.

### Changed
- **Home's group filter on iOS and iPadOS is a menu at the top left.** The All / group strip above the cards is gone; a button where Select used to be shows the current group and opens a menu of All and every group, the current one checked. It appears only once a server has a group, and Home's cards now always fill the screen like Servers.

### Removed
- **Removed the Select multi-select button on iOS and iPadOS.** Home and Servers keep a cleaner navigation bar without batch selection controls on mobile.

### Fixed
- **Menus, settings and alerts no longer fall back to English in Chinese.** The AppKit/UIKit rebuild left 103 strings out of the string catalogs — the Mac menu bar, iOS Settings headers, the redaction menus, close and delete confirmations, file dialogs, monitor cards and the log viewer among them. They now carry zh-Hans translations on both platforms.
- **The Ghostty terminal settings page speaks Chinese too.** The native Mac and iOS settings rows showed the catalog's raw English names and descriptions, bypassing the localized wording; they now use the translated titles and full descriptions for all 66 settings, along with the option names, range hints and search.
- **Returning to Tamio on iOS no longer reconnects every server from scratch.** Switching apps or entering background now pauses live-status polling without tearing down `MonitorSession` connections or wiping cached readings, and `sceneWillResignActive` (Control Center, Notification Center, Face ID) no longer stops live updates.
- **iOS identities no longer show "Unknown Error" or an "Ungrouped" header.** Updated `RDIdentity.shortDescription()` to describe username-less SSH keys using `authDescription` (such as `Key pair · ed25519`) instead of falling back to `"Unknown Error"`, and hid the `"Ungrouped"` section header on iOS when an identity has no group.
- **iOS terminal stays above the keyboard and closes in one step.** Pinned the terminal surface's bottom edge to `keyboardLayoutGuide` so raising the software keyboard resizes the terminal above it instead of covering input, and confirming "Close Session" now ends the session and dismisses the terminal screen immediately instead of requiring a second tap.
- **iOS and iPadOS launch cleanly without a black screen.** Declared `UISceneDelegateClassName` (`TamioSceneDelegate`) explicitly in `UIApplicationSceneManifest`, added a scene-connection fallback when upgrading over persisted SwiftUI sessions, and fixed `RXUIEmptyStateView` centering inside table and collection `backgroundView` containers.
- **The empty Home page on iOS centres its message like the other tabs.** Without server groups, Home's card list now fills the screen under the navigation and search bars as Servers and Snippets do, so "Save a server to reach it in one click" no longer sits about 85 points lower than their empty states.

## [0.3.3] - 2026-12-09

### Changed
- **Rebuilt the Mac and iOS/iPadOS interfaces in pure AppKit and UIKit.** Every
  screen on macOS (`Application/Tamio`) and iOS/iPadOS (`Application/TamioMobile`)
  now uses native AppKit/UIKit controls (`NSTableView`/`UITableView`,
  `NSCollectionView`/`UICollectionView`, CoreGraphics gauges and charts, native
  Runestone editing, and direct Ghostty mounting) with no SwiftUI hosting bridges,
  eliminating UI lag during sidebar slides, scrolling, and page switches.
- **The rebuilt interface keeps the Assistant and WebDAV sync.** The Assistant
  keeps its sidebar row and ⌘6; WebDAV stays the sync backend under Settings ›
  General › Sync on the Mac and iOS. The monitor keeps its Containers card and
  the network card's virtual-interface group, and Files keeps the typed path
  bar and Go to Folder.
- **Updated Ghostty and Sparkle.** Ghostty (`libghostty-spm`) is updated to
  `2.2.2026120701` (with `font-thicken` defaulting to off for cleaner Latin and
  CJK strokes), and Sparkle is updated to `2.10.1`.
- **Faster navigation and cleaner iPad layouts on iOS and iPadOS.** The iPad split view caches open Terminal, Monitor, and File Transfer screens across sidebar switches, Monitor adapts to a two-column grid on wide iPads while reusing disk rows in place, Home and Snippets only invalidate layout on actual width changes, Servers refreshes live metrics in place on a timer, and deleting a server closes its open terminals and transfers.

### Added
- **Hover close button and multi-select for sidebar sessions.** Hovering over any session row in the sidebar reveals a quick close (`×`) button; `⌘`-click and `⇧`-click select multiple session tabs so you can right-click to close them in one step.
- **Multi-select and batch delete on Servers and Home.** Both the Servers list and Home card grid now support `⌘`-click, `⇧`-click, and `⌘A` multi-selection, with right-click context menus (and Delete/`⌘⌫`) to open terminals, copy addresses, or delete multiple servers at once.
- **Multi-select and quick session closing on iOS and iPadOS.** Home and Servers on iPhone and iPad now support Select mode (and two-finger pan selection on Servers) with batch Open Terminal and Delete actions, server cards and rows show country flags, iPad sidebar session rows include a direct close (`×`) button, and the iPhone Sessions tab adds a Close All action.

### Fixed
- **Server status no longer holds on to every reading it took.** Each round
  of status left its finished command, and everything that command printed,
  on the connection until the connection closed; with a few dozen servers
  that came to hundreds of megabytes within hours, and more work for every
  round after. A finished command is now let go at once. ([#23](https://github.com/missuo/tamio/pull/23))
- **Tamio no longer grows by hundreds of megabytes over days.** Each time a
  connection was dropped on a link that had gone quiet (the Mac slept, the
  network changed, a server stopped answering), about 96 KB of it stayed in
  memory for good; server status reconnects all day, so a Mac left running
  reached 500 MB and more. The connection is now let go of in full. ([#22](https://github.com/missuo/tamio/pull/22))
- **Opening Servers on macOS 15 no longer crashes** when the toolbar lays out the
  privacy menu's icon. ([#20](https://github.com/missuo/tamio/pull/20))
- **Clicking the Dock icon restores a minimized main window.** When the main
  window was minimized (including with "Minimize windows into application icon"
  enabled), clicking Tamio's Dock icon or running `open -a Tamio` now
  deminiaturizes the window and brings it to the front. ([#21](https://github.com/missuo/tamio/issues/21))
- **Smoother sidebar transitions and cleaner toolbar icons.** Group tabs no longer
  overlap the sidebar, toolbar icons no longer carry Liquid Glass capsules or clip
  at the edges, and sidebar and table rows stay steady when showing or hiding the
  sidebar.
- **Home and Snippets card grids resize cleanly without extra gaps.** Replaced `NSCollectionViewFlowLayout` with a deterministic grid layout that tracks the scroll view's live width on window enlarge/shrink, added balanced bottom padding on Home server cards, and moved Home and Monitor scroll areas below the toolbar so scrolled content never bleeds behind toolbar controls.
- **Monitor, Identities, and Port Forward layouts align edge-to-edge.** Replaced loose `NSStackView` column sizing in Monitor and Identities with explicit Auto Layout constraints so every card fills its column cleanly, restored visible progress bar tracks and Y-axis label margins in Monitor charts, vertically centered Port Forward table rows, and added padding to `RXTagView` so tags like `Local` are never clipped.
- **iPad detail grids and charts stay clear of the sidebar and show visible tracks.** Pinned Home, Snippets, and File Transfer detail views to safe-area horizontal bounds on iPad, improved iPad sidebar selection contrast, restored visible track contrast and dynamic Y-axis label margins in UIKit charts, and fixed a debug-only `CFString` retain leak in `AES.swift`.

## [0.3.2] - 2026-12-08

### Added
- **Hover close button and multi-select for sidebar sessions.** Hovering over any session row in the sidebar reveals a quick close (`×`) button; `⌘`-click and `⇧`-click select multiple session tabs so you can right-click to close them in one step.
- **Multi-select and batch delete on Servers and Home.** Both the Servers list and Home card grid now support `⌘`-click, `⇧`-click, and `⌘A` multi-selection, with right-click context menus (and Delete/`⌘⌫`) to open terminals, copy addresses, or delete multiple servers at once.

## [0.3.1] - 2026-12-08

### Fixed
- **Home and Snippets card grids resize cleanly without extra gaps.** Replaced `NSCollectionViewFlowLayout` with a deterministic grid layout that tracks the scroll view's live width on window enlarge/shrink, added balanced bottom padding on Home server cards, and moved Home and Monitor scroll areas below the toolbar so scrolled content never bleeds behind toolbar controls.
- **Monitor, Identities, and Port Forward layouts align edge-to-edge.** Replaced loose `NSStackView` column sizing in Monitor and Identities with explicit Auto Layout constraints so every card fills its column cleanly, restored visible progress bar tracks and Y-axis label margins in Monitor charts, vertically centered Port Forward table rows, and added padding to `RXTagView` so tags like `Local` are never clipped.

## [0.3.0] - 2026-12-08

### Changed
- **Rebuilt the Mac and iOS/iPadOS interfaces in pure AppKit and UIKit.** Every
  screen on macOS (`Application/Tamio`) and iOS/iPadOS (`Application/TamioMobile`)
  now uses native AppKit/UIKit controls (`NSTableView`/`UITableView`,
  `NSCollectionView`/`UICollectionView`, CoreGraphics gauges and charts, native
  Runestone editing, and direct Ghostty mounting) with no SwiftUI hosting bridges,
  eliminating UI lag during sidebar slides, scrolling, and page switches.
- **Updated Ghostty and Sparkle.** Ghostty (`libghostty-spm`) is updated to
  `2.2.2026120701` (with `font-thicken` defaulting to off for cleaner Latin and
  CJK strokes), and Sparkle is updated to `2.10.1`.

### Fixed
- **Server status no longer holds on to every reading it took.** Each round
  of status left its finished command, and everything that command printed,
  on the connection until the connection closed; with a few dozen servers
  that came to hundreds of megabytes within hours, and more work for every
  round after. A finished command is now let go at once. ([#23](https://github.com/missuo/tamio/pull/23))
- **Tamio no longer grows by hundreds of megabytes over days.** Each time a
  connection was dropped on a link that had gone quiet (the Mac slept, the
  network changed, a server stopped answering), about 96 KB of it stayed in
  memory for good; server status reconnects all day, so a Mac left running
  reached 500 MB and more. The connection is now let go of in full. ([#22](https://github.com/missuo/tamio/pull/22))
- **Opening Servers on macOS 15 no longer crashes** when the toolbar lays out the
  privacy menu's icon. ([#20](https://github.com/missuo/tamio/pull/20))
- **Clicking the Dock icon restores a minimized main window.** When the main
  window was minimized (including with "Minimize windows into application icon"
  enabled), clicking Tamio's Dock icon or running `open -a Tamio` now
  deminiaturizes the window and brings it to the front. ([#21](https://github.com/missuo/tamio/issues/21))
- **Smoother sidebar transitions and cleaner toolbar icons.** Group tabs no longer
  overlap the sidebar, toolbar icons no longer carry Liquid Glass capsules or clip
  at the edges, and sidebar and table rows stay steady when showing or hiding the
  sidebar.

## [0.2.45] - 2026-11-27

### Changed
- **The assistant's composer card has twelve-point padding.** Its sides and top
  are twelve points, and the send row sits ten points above the bottom.

## [0.2.44] - 2026-11-27

### Changed
- **The assistant's composer has padding around its whole edge again.** The
  send row sits eight points above the bottom, level with the space beside the
  input, instead of touching the card's edge.

### Fixed
- **A pending image opens a preview when clicked.** Before, a pasted or picked
  image could only be sent or removed.

## [0.2.43] - 2026-11-27

### Changed
- **The assistant's message actions are always visible.** Copy, regenerate,
  fork and delete used to appear only under the pointer, which made a reply
  card grow and shrink as the mouse moved over it.
- **The assistant's composer is tighter.** The card no longer adds its own
  padding around the input, the send row sits two points from the bottom, and
  the attach, scope and send controls share one centre line.

## [0.2.41] - 2026-11-26

### Changed
- **The assistant's send row sits closer to the input.** Its bottom padding is
  two points, so the composer no longer carries extra space under the send
  button.

## [0.2.40] - 2026-11-26

### Fixed
- **⌘V pastes a screenshot into the assistant's composer.** Before, only the
  attach menu's Paste Image worked. Text pastes as before.

## [0.2.39] - 2026-11-26

### Added
- **The AI assistant can see images.** Attach up to four screenshots or
  photos to a message, or paste one from the clipboard. Images are scaled,
  rotated upright and compressed before they are sent, and stay in the
  conversation's own folder on disk. Remote providers receive them as image
  blocks; images are not available with on-device Apple Intelligence.

### Changed
- **The assistant's composer starts two lines tall.** The scope and send row
  sits closer to the input and shares its centre line.

## [0.2.38] - 2026-11-26

### Fixed
- **Assistant replies render their Markdown.** Headings, bold and italic text,
  lists, quotes, fenced code and tables are drawn as such, instead of showing
  their `#`, `**` and `|` markers as plain text.

## [0.2.37] - 2026-11-26

### Changed
- **The AI assistant's context budget goes up to 1M tokens.** The assistant
  settings offer 256K, 512K and 1M alongside the smaller budgets, so long
  server sessions keep more of their history before earlier turns are
  condensed.

## [0.2.36] - 2026-11-26

### Added
- **AI 助手，直接在 Tamio 里管理服务器。** Assistant 是侧边栏里的新页面：可以和 OpenAI、Anthropic、Gemini、DeepSeek、Ollama 或任意兼容端点对话，macOS 26 起也可以使用端侧的 Apple Intelligence；助手通过 Tamio 自己的 MCP 工具读取实时指标、跨服务器运行命令、管理服务器和代码片段，改动前会在对话里显示审批卡片，操作照常写入每台服务器的智能体历史。支持多会话、按服务器/分组/自选主机限定范围、每个会话单独选择模型、运维技能（内置与 SKILL.md 文件/URL 导入）、思考过程、重新生成、编辑并重发、从任意消息分叉、压缩为新会话、导出 Markdown，以及跨会话记忆和上下文裁剪。API Key 只存储在钥匙串中。

## [0.2.35] - 2026-11-13

### Changed
- **WebDAV uploads and downloads are separate.** Upload merges what is on
  the server and sends this device's servers, identities (passwords and
  private keys included), snippets, port forwards, known hosts, settings and
  agent activity. Download merges the server's copy into this device without
  uploading, after a confirmation. Automatic upload runs when enabled and
  every chosen number of minutes while Tamio is open; downloading is manual.
- **The WebDAV setup takes an address and a path.** The server address and
  the file's path are separate fields; an optional User-Agent is sent when
  the server wants one, the WebDAV password can be remembered, and the last
  successful sync is shown.

## [0.2.34] - 2026-11-13

### Added
- **Sync through WebDAV, with your own passphrase.** Servers, identities —
  user names, passwords and private keys included — snippets, port forwards,
  known hosts, settings and agent activity are kept in one file on your
  WebDAV server. The file is sealed on this device under a passphrase you
  choose, before anything is uploaded, so the server holds only ciphertext.

### Changed
- **The iCloud Sync entry is hidden for now.** Its code stays in place while
  WebDAV is the sync offered in Settings.

### Fixed
- **Closing a session moves through every tab, not only its server's.** The
  page after the closed one was looked for only among that server's pages, so
  a server with one terminal still fell back to Home with other sessions
  open, and ⌘W looked like it had not changed. The whole session list is
  walked now: the page after the closed one, across servers, else the page
  before it, and Home only when no session remains.

## [0.2.33] - 2026-11-13

### Fixed
- **Closing a session from the sidebar shows the next page.** Moving to the
  page after the one closed worked only with ⌘W; a session closed from the
  sidebar's menu still fell back to Home with another page of the same server
  open. However a session ends, its next page now takes its place — the
  previous one when it was the last — and only the last page returns Home.

## [0.2.32] - 2026-11-13

### Changed
- **Closing a session moves to the next one.** On a server with several pages
  open, ⌘W now shows the page after the one it closed — closing Terminal
  shows Files, closing Files shows Monitor — and only the last page falls
  back to the one before it. Closing the only page still returns Home.

## [0.2.31] - 2026-11-12

### Fixed
- **⌘Q quits from the terminal.** Ghostty binds ⌘Q to its own quit action,
  and its terminal view takes any key that matches a binding before the menu
  is asked, so on a terminal page the keystroke never reached Tamio's Quit —
  and Ghostty's own quit does nothing outside Ghostty's app, which left ⌘Q
  doing nothing at all. It now quits Tamio from any page, as it always did
  everywhere else.

## [0.2.30] - 2026-11-12

### Changed
- **Network under Disks.** The right column has room for the interface list
  now that the virtual ones fold, and the left had grown a card longer than
  the right: containers sit under Memory, network under the disks.

### Fixed
- **The containers card shows.** In 0.2.29 it never did, on servers with
  Docker and without: the card waited for a reading that only its own task
  could start, and a view that draws nothing runs no task at all, so nothing
  was ever asked and nothing was ever drawn. The dashboard asks now and the
  card draws what comes back.

## [0.2.29] - 2026-11-12

### Changed
- **The monitor fits one screen on a container host.** Network moved up the
  left column, under Memory, and Disks down the right, under the throughput
  charts, so the long lists and the short ones stop trading places. The
  containers now open the way the network card's virtual interfaces do:
  collapsed, with how many are running and how many stopped kept in view.
  Nothing is hidden either way, and a machine with a dozen containers no
  longer needs a scroll to reach its disks.

## [0.2.28] - 2026-11-12

### Changed
- **The network card lists the server's own interfaces.** Docker's bridges,
  the pairs that lead into containers and loopback now sit under a Virtual
  Interfaces row with their count, collapsed until you open it: on a
  container host that was two dozen lines ahead of everything you actually
  watch. The bars keep one scale either way, so opening the group does not
  move the others, and a machine whose only interfaces are virtual ones (a
  container itself) still lists them as its own.

### Fixed
- **The containers card is where you would look for it.** It arrived under
  the network card, which on a container host is two dozen rows long, so
  the figures 0.2.26 promised went by unseen; they now sit with the host's
  own processor, memory and disks.

## [0.2.27] - 2026-11-12

### Fixed
- **Auto-updates install again.** Releases from this repository were signed
  for Sparkle with a key that did not match the one built into the app, so an
  installed copy refused the update it was offered and only downloading the
  disk image by hand worked. The feed now carries the app's own key, and a
  release whose appcast does not verify is stopped before it is published.

## [0.2.26] - 2026-11-12

### Added
- **Containers in the monitor.** A server that runs Docker now gets a
  Containers card in the monitor, under Network and Graphics: the same rows
  as the inspector's Containers tab — CPU, memory, block and network I/O for
  every container, with the menu that starts, stops, restarts, shows the logs
  of or opens a shell in one. A server without Docker gets no card, and the
  readings only run while the monitor or the tab is on screen.

## [0.2.25] - 2026-11-08

### Fixed
- **Paste protection confirms with Return.** In the warning about text that
  could run commands, Return now pastes and Escape cancels, as the sheet's
  buttons promise; the preview used to hold the keyboard, so Paste took a
  click.

## [0.2.24] - 2026-11-08

### Added
- **Files asks before it copies over something.** When an item you copy,
  drag or upload has the name of one already in the folder it goes to, Files
  asks whether to replace it, keep both (the copy is named like
  “notes 2.txt”), skip it, or cancel; before, a file there was overwritten
  without a word. A folder copied onto a folder is still merged into it.
  ([#18](https://github.com/missuo/tamio/issues/18))

### Changed
- **Quitting closes Tamio at once.** ⌘Q no longer asks while terminals are
  open; their sessions close with it. Closing a session on its own still asks
  first, unless Settings › General › Sessions › Ask before closing a session
  is off.

## [0.2.23] - 2026-11-07

### Changed
- **The File menu's Close closes the page in view, as ⌘W does.** SwiftUI's
  own Close closed the window, which leaves Tamio in the background looking
  as though it had quit. Its action is now the one ⌘W already had — the
  terminal, files or monitor page on show — and it is greyed out on the
  pages without one. The title and ⌘W stay as macOS draws them; a rebuilt
  menu bar is rewritten on the next run-loop pass, where removing the item
  only made SwiftUI put it straight back.

## [0.2.22] - 2026-11-07

### Added
- **Frosted glass, on by default.** The whole window is see-through: your
  desktop's colour comes through the blur, under a light neutral tint that
  keeps text readable over a white or a dark wallpaper alike, and grey text
  on glass is a step lighter (darker in Light mode) than on solid colour.
  Cards and the sidebar are a light tint over it instead of a solid fill, and
  the terminal's background is mostly see-through (opacity 0.3), the same
  glass as the window with a wash of its theme's colour. In Light mode,
  unless you picked a theme or colours of your own, the terminal takes a
  light theme (Apple System Colors Light), so it is a white wash over the
  glass with dark text rather than a dark one. Turn it off under
  Settings › Appearance › Frosted glass; macOS's Reduce transparency makes
  it solid too. A background opacity you set under Terminal stays as it is.

### Changed
- **One set of icons across the app.** Every icon (the sidebar, the
  toolbars, menus, Settings, cards and empty pages) is now Lucide's, drawn to
  one grid and stroke, as symbols that size with the text beside them as SF
  Symbols do, instead of SF Symbols of different weights. The sidebar's are a
  step softer than its titles and full ink on the selected row. The sidebar
  button keeps the Mac's own symbol, and a snippet's icon, which you pick,
  stays as it was.
- **The sidebar stays put, and the content slides over it.** The sidebar is
  a panel inset from the window's edge, with the window's buttons and the
  sidebar button on it. Hiding the sidebar slides the content's edge across
  to fill the window; showing it slides the edge back. The sidebar button is
  always in the same place, beside the window's buttons, and Home's group
  switcher sits in the toolbar, lined up with the cards. The sidebar has a
  fixed width.
- **No capsules around buttons.** The toolbar's buttons are plain symbols
  over the window, with no Liquid Glass capsule around each: the sidebar
  button, the search field (a flat field) and the rest. The one exception is
  each page's primary action, a small accent capsule that says “+ New”
  (its whole name, such as New Server, is its tooltip). Home's group switcher has no capsule track either.
- **A simpler Settings toolbar.** Only search is in it. Back and Forward are
  gone (the categories are always beside the page); Undo, Redo and Reset
  Terminal Settings (in the ⋯ menu) are beside a terminal category's title,
  where they apply. The live terminal preview no longer has a toggle: it is
  on the Text, Colors, Cursor and Window pages, beside the settings when
  there is room and above them when not.
- **The server editor's credentials line up.** The Password, SSH key and
  None switch is a row of its own, Sign in with, starting where the fields
  above it do, and the notes under a field start where the field does.
- **About Tamio reads in lines.** Tamio's copyright stands on its own, and
  below it, apart, what Tamio is based on: Rayon, with one copyright to a
  line.
- **Pages no longer scroll into the toolbar.** With the toolbar's capsules
  gone, a page scrolled up ran under its buttons and search field; it now
  fades out as it reaches the toolbar.
- **Acknowledgements list the contributors.** Settings › About ›
  Acknowledgements names everyone who has contributed to Tamio on GitHub, in
  place of the maintainer's name.
- **No address under the terminal.** The `user@host` line under every
  terminal is gone; the sidebar and the title already name the server. Live
  CPU and memory still show there while a monitor is open.
- **Snippets' groups are tabs.** They were a menu at the toolbar's leading
  edge, over the sidebar, which without a capsule showed only its arrows;
  they are now tabs like Home's, lined up with the page.
- **Tabs look like tabs.** Home's groups and a server's Terminal, Files and
  Monitor sit in a light track with the selected one raised, as a Mac
  segmented control is, instead of reading as plain words.

### Fixed
- **⌘W closes the page in view, never the window.** The File menu's Close
  would take the main window away and leave Tamio in the background looking
  as though it had quit; ⌘W keeps closing the terminal, files or monitor
  page on show.
- **The Servers list scrolls smoothly.** With 60 servers, a third of the
  frames of a scroll came late. Each row and each of its three buttons
  tracked the pointer, so every frame tested hundreds of regions and drew the
  row under the pointer again; the list now tracks it once and moves a single
  highlight. Rows are drawn only when what they show changes, and only the
  ones in view are laid out.
- **The sidebar opens and closes smoothly.** The window's split view laid
  out its toolbar again at every frame of the slide, which took a sixth of
  each frame, and Home's group switcher slid its selection with an effect
  that followed its place in the window, so it was drawn and measured again
  at every frame too: Home ran at about 30 frames a second while the sidebar
  moved. The toolbar now stays still, the switcher's selection slides within
  it, and while the sidebar slides nothing on the page is tested for the
  pointer, which took a fifth of each frame with many servers.
- **Showing or hiding the sidebar keeps the columns.** The Servers list
  dropped a column, and Home a column of cards, when the sidebar opened. The
  columns are now chosen for the width with the sidebar open, so hiding it
  gives the names and the cards more room instead. The list's columns are
  also chosen as its rows are laid out, so the header and the rows agree at
  every width, and only the rows in view are laid out.
- **Terminal, Files and Monitor are centred over the page.** With the
  sidebar open they were centred on the window, to the left of the page's
  middle; they now stay over its middle as the sidebar shows or hides.
- **White text on purple buttons in Dark mode.** “+ New”, Connect and the
  other filled buttons had near-black text on a light purple; in Dark mode
  they are now a deeper indigo with white text, as in Light mode.
- **No black lines on glass in Dark mode.** Dividers, such as the one under
  the Servers list's header, were a solid grey made for the solid window and
  read as black stripes over the glass; on glass they are now a faint light
  line.
- **Going to Home no longer jolts its group tabs.** They showed at the
  toolbar's edge for a frame and then moved across to the cards; they now
  appear in their place.
- **The snippets panel's button matches the sidebar's.** It had become
  Tamio's own icon while the sidebar button kept the Mac's; both are now the
  Mac's sidebar symbols, one the mirror of the other.

## [0.2.21] - 2026-11-06

### Fixed
- **An update keeps the permissions you gave it.** Releases were signed ad
  hoc, so macOS saw every update as a different program and asked for the
  Desktop, Documents and the like again. Releases carry the repository's own
  signing certificate now, whose signature stays the same across versions, so
  what you granted once stays granted. The certificate is not Apple's: the
  release is not notarized, and the first launch of a downloaded copy still
  wants `xattr -cr` (or a right-click → Open) once.
- **Updates come from this repository.** The app read the upstream project's
  release feed, so a release here never reached installed copies — and the
  update signature check, pinned to the upstream's key, would have refused
  them anyway. The feed and the key are this repository's own now.

## [0.2.20] - 2026-11-06

### Added
- **The file panel's path bar takes a typed address.** The pencil beside the
  breadcrumbs turns the path bar into a text field: Return goes there, Esc
  puts the crumbs back. A relative path goes against the folder on show, and
  a leading `~` is home — on a server, that server's own home, which Go to
  Folder now honours as well.

### Changed
- **⌘W moves to the server's next open page instead of leaving it.** Closing
  the monitor lands on Files, closing Files lands on the terminal, and a
  closed page is replaced by its nearest neighbour still open. When it is the
  server's last open page, ⌘W closes the whole session as before.
- **⌘W closes a live session without asking.** The confirmation that asked
  whether to close the session stays for the sidebar menus, where the click
  is less deliberate; ⌘W already is the user saying close.

## [0.2.19] - 2026-11-06

### Added
- **Tamio tells you when it blocks a program's copy to the clipboard.** A
  program in the terminal, such as tmux or Neovim on a server, can ask to copy
  text with OSC 52. Tamio blocks this, and used to do it silently, so the
  program said "Copied" while the clipboard kept what it had. A notice at the
  top of the terminal now says the copy was blocked, without showing the
  text, and **Allow Once** lets the latest copy through. Closing the notice
  keeps it away for 30 seconds. **Let programs copy to the clipboard**, under
  Settings › Mouse & Clipboard, allows every copy; it is off unless you turn
  it on. Programs still can never read the clipboard.

### Changed
- **⌘W closes the session in view instead of the window.** The File menu's
  Close command is gone, so ⌘W no longer takes the window away from under a
  terminal; it closes the terminal, files or monitor page on show. Quit stays
  on ⌘Q.

### Fixed
- **Drag and drop works between the file panes again.** On recent macOS,
  SwiftUI hands the drop site item providers with no types in them, so a
  drop on a pane did nothing. The pane now reads the drag pasteboard
  directly when that happens, and a drop from Finder uploads just the same.

## [0.2.18] - 2026-11-05

### Changed
- **Copy Address copies only the host.** It used to add the port
  (`host:22`), which had to be trimmed off before pasting the address into
  anything else. Copy Command still includes the port when it isn't 22.

### Fixed
- **Programs on the server use all 256 colours.** Tamio told the server its
  terminal was a plain `xterm`, which has 8 colours, so shells such as zsh
  left out the rest: zsh-autosuggestions' grey suggestion looked just like
  the typed text. It now asks for `xterm-256color`.
- **Country flags keep their full width beside long server names.** On a
  card, in the server list and in the inspector, a long name squeezed the
  flag down to a thin sliver; the flag now stays whole.

## [0.2.17] - 2026-10-23

### Fixed
- **Servers saved before 0.2.16 connect again.** The SSH library 0.2.16
  brought in asks a server for its Ed25519 host key first, where the one
  before asked for ECDSA, so every server whose key Tamio had saved looked as
  if its key had changed and was refused as offline. Tamio now asks each
  server for the kind of key it has saved, as OpenSSH does, so saved keys
  keep working and none has to be forgotten.

## [0.2.16] - 2026-10-23

### Fixed
- **RSA keys sign in to current OpenSSH servers.** OpenSSH 8.8 and later
  refuse RSA signatures made with SHA-1, the only kind Tamio made. RSA keys
  now sign with SHA-256 or SHA-512 when the server takes them, whether the
  identity stores the key or an SSH agent such as 1Password holds it. The
  SSH library behind this is updated, with fixes for flaws a malicious
  server could use against the connection.

## [0.2.15] - 2026-10-23

### Fixed
- **A server can sign in with an SSH agent's key from its editor.** The Key
  picker lists identities that use an SSH agent next to stored keys, each
  named with its agent, such as 1Password. Editing a server that signs in
  through an agent keeps that identity instead of turning it into an empty
  password, and a sign-in the agent could not make says why, in the app's
  language.

## [0.2.14] - 2026-10-23

### Changed
- **Live status costs the server less.** A refresh used to hold the server
  for a second to sample its counters twice; now only the first refresh of a
  connection does, and the rates of every later one come from the previous
  refresh's sample, so a round is a single read with no wait. Linux reads
  only the cpu rows of /proc/stat (the interrupt row ran to tens of
  kilobytes on large servers), and the quiet sessions behind the server
  cards, the Servers table and the menu bar read the summary alone: no
  per-core rows, disk I/O, TCP counters, addresses or GPU probe. Those are
  read for the monitor page, and for the inspector while it is open.

### Fixed
- **Settings › MCP shows the whole prompt.** A settings row whose control
  is a block of wrapped text (the Prompt, and the two commands under Set Up
  an Agent) was laid out as tall as the text unwrapped, so the prompt ran
  past its card into Agent Activity and the Copy buttons sat on the
  dividers.
- **The sidebar stays put when the window is shrunk.** After Settings, or
  a terminal, Files or Monitor page, had been open in a larger window, the
  page kept out of sight held the window's content at that size, so
  shrinking the window from its left or bottom edge pushed the sidebar off
  the left edge and the Settings row off the bottom.

## [0.2.13] - 2026-10-21

### Added
- **A terminal reconnects by itself.** A server's terminal whose connection
  drops, or that could not connect, tries again three times, ten seconds
  apart, saying so in the terminal; after that it stays closed with
  Reconnect. A shell you exited, a session you closed, and a sign-in the
  server refused are left alone.

### Changed
- **Home's group switcher no longer offers No Group.** Servers in no group
  are under All; a choice of their own read as a group.

## [0.2.12] - 2026-10-21

### Fixed
- **Load from File… did nothing in New SSH Key.** The file picker is now
  attached to the sheet that is open instead of the window behind it, so it
  appears. (#12)

## [0.2.11] - 2026-10-20

### Fixed
- **0.2.10 could crash on launch or on Home.** The new card grid trapped
  when SwiftUI asked it for its ideal size with an unbounded width, which
  some windows do; the grid now treats any width no row of cards could have
  as one column.

## [0.2.10] - 2026-10-20

### Added
- **A terminal on this Mac.** File › New Local Terminal (⌘T), or New Local
  Terminal in a menu bar server's menu, opens your login shell in a Tamio
  terminal, with your Ghostty settings, listed under Sessions as This Mac.
  When the shell exits, New Shell starts another in its place.

### Fixed
- **The sidebar slides open smoothly, and the toolbar holds still.** Three
  things went wrong at once on macOS 26. The search field was the system
  one, which folded to an icon while the toolbar was briefly short of room
  mid-slide; it is now Tamio's own, which never folds. The sidebar button
  was AppKit's, which it moves into the sidebar's part of the toolbar
  partway through the slide and dropped into the » menu until the slide
  ended; it is now Tamio's own, in the content's part. And Home's cards were
  laid out again at every frame, with the OS line measured three ways and
  the buttons each time, so with live status on a frame took up to 100 ms
  and the sidebar jumped halfway; the cards now measure those once, and the
  grid moves cards instead of rebuilding rows. Cards also fill the row, with
  no space left over at the right. The 0.2.9 change that moved the page by
  an offset is gone: it made the cards jump instead.

## [0.2.9] - 2026-10-20

### Added
- **Sign in with keys an SSH agent holds.** An identity can now use an SSH
  agent instead of a stored key: the system agent, 1Password's, or any other
  socket such as Secretive's or gpg-agent's. The agent signs; the private key
  never comes into Tamio, and only the socket and, if you choose one, the key
  to offer are kept and synced. Edit an identity, choose SSH agent, and pick
  one of the agent's keys or let each be tried in turn. Importing from
  ~/.ssh/config offers the agent a host names with IdentityAgent, and reuses
  an agent identity already made for it.

### Fixed
- **The sidebar slides open with less stutter.** On macOS 26 the sidebar
  floats over the page, and every step of its slide moved the page's margin,
  so the whole page was laid out again at each frame. The page now moves
  with the sidebar without being laid out, and is laid out once, after an
  opening slide stops or as a closing one starts.

## [0.2.8] - 2026-10-19

### Fixed
- **The sidebar slides open smoothly.** Showing the sidebar stuttered, worst
  on Home and with terminals open: every step of the slide redrew Home's
  server cards, laid out again every terminal, Files, Monitor and Settings
  page kept behind the one in view, and told each terminal's server its new
  size. Pages out of sight now keep their size until they are shown, Home
  redraws only when its inspector would change width, and a terminal's server
  hears its size once it has settled.

## [0.2.7] - 2026-10-19

### Changed
- **Closing the window keeps Tamio running in the background.** Clicking the
  close button or pressing ⌘W closes the window without quitting the app, so
  the MCP server, port forwards and open terminals stay connected and the
  window opens again at once from the Dock, the menu bar or ⌘0. While the
  window is closed, background status polling pauses (waking on demand when an
  agent asks for metrics, if Live server status is on), Files and Monitor
  pages close, and App Nap is allowed whenever no SSH session is active. Quit
  (⌘Q) still quits the app.

## [0.2.6] - 2026-10-19

### Added
- **A server can sign in with no password or key.** Credentials in New or
  Edit Server has a third choice, None, for a server that trusts the
  connection itself, as Tailscale SSH does: Tamio asks to sign in with
  nothing, and the server lets the user in. Terminals, Files, live status,
  snippets, port forwards, the menu bar and agents all sign in that way; a
  server that wants credentials after all says which. Agents set it with
  `"auth": "none"` in add_host or update_host; list_hosts shows `none` for
  such a server and `missing` for one Tamio has nothing to sign in with.
- **Import servers from OpenSSH configuration.** Servers › Import previews
  concrete Host aliases with their effective address, user, port, credentials,
  source location and compatibility warnings. Includes and defaults are
  resolved by the Mac's OpenSSH using a frozen, inspected configuration,
  with the Mac's own /etc/ssh/ssh_config applied after yours, as ssh does;
  Match exec requires explicit trust, and resolution has cancellation, time
  and output limits. Private keys are copied only with permission, shared
  keys are reused, and existing servers are skipped unless explicitly updated.
  ProxyCommand and supported single- or multi-hop ProxyJump connections are
  preserved, with a warning about local configuration and key dependencies.
  The source files and OpenSSH known_hosts are never modified or imported;
  unsupported authentication, forwarding and trust policies are disclosed
  before confirmation. Dynamic Includes that cannot be inspected safely are
  rejected. Available in English and Simplified Chinese.
- **Tamio speaks Simplified Chinese.** On a Mac set to Simplified Chinese,
  its pages, sheets, settings and the terminal's configuration catalog are in
  Chinese; server names, addresses, paths and commands stay as they are. What
  agents are told through MCP stays in English, so they read it the same on
  every Mac.

## [0.2.5] - 2026-10-19

### Added
- **Settings sync between your Macs.** Light or dark, the terminal's whole
  configuration (fonts, colours, cursor, keys) and font size, the session
  switches, hidden files, the connection timeout, and live status with its
  refresh now go through iCloud sync like your servers do, under the new
  Settings switch in iCloud Sync. Each setting keeps its latest change, so
  changing the font on one Mac and the theme on another keeps both. Whether
  the MCP server runs, the agents allowed to act without asking, and update
  checks stay with each Mac.
- **Paste files to upload them.** Copy files or folders in Finder, then press
  ⌘V in a server's pane in Files: they upload to the folder it shows, like a
  drop. In the Mac's pane, ⌘V copies them there. The server's pane takes the
  keyboard when Files opens; a click among the files gives it to a pane.
- **Files follows the terminal's folder.** Turn on Shell integration in Edit
  Server › Advanced, and each new terminal on that server reports its folder
  at every prompt; switching to Files then opens the folder the terminal was
  last in, and the pane's Actions menu has Go to Terminal's Folder. It works
  with bash, zsh and fish, lasts only for the session and changes nothing on
  the server. A server whose shell reports its folder by itself needs no
  switch. Browsing elsewhere in Files stays put until the terminal moves.

### Fixed
- **Terminals open on JumpServer bastions.** A JumpServer (Koko) bastion
  closed the session right after signing in, because Tamio sent the window
  size before asking for a shell and the bastion never answered. The size now
  follows the shell, so its asset menu appears. When a server refuses the
  terminal or the shell, the terminal now says so instead of only Connection
  Closed.

## [0.2.4] - 2026-10-18

### Added
- **A proxy command for a server.** In Edit Server › Advanced, a Proxy command
  field carries the connection through a command instead of directly to the
  address, the way ssh_config's ProxyCommand does: a Cloudflare Access tunnel
  is `cloudflared access ssh --hostname %h`, where `%h` is the address and
  `%p` the port. Terminals, SFTP, live status, port forwards, snippets and
  agent commands all go through it, and a command that fails to start says
  why. It is kept with the server and synced. Left empty, the server connects
  directly, as before.

### Fixed
- **The group switcher no longer flashes on a click.** Choosing a group, or
  clicking the one already chosen, showed a large glass lens and snapped the
  selection back for a moment; the selection now slides to the new group, and
  the server cards stay put instead of animating as the list changes.

## [0.2.3] - 2026-10-18

### Added
- **Home shows one group at a time.** A switcher at the top left of the
  toolbar, beside search and New Server, lists All, every group a server is
  in, and No Group for the servers in none; a click shows only that group's
  cards, and the choice is kept for the next launch. It appears once a
  server has a group.

## [0.2.2] - 2026-10-18

### Changed
- **New Server starts on the first SSH key.** With a key in Identities, the
  dialog opens with SSH key chosen and the first key picked; a password is a
  click away. With no key yet it starts on Password, as before.

### Fixed
- **A right-click anywhere on a session row opens its menu.** The menu
  answered only a click on the row's text or symbols; the space between
  them, and above and below, did nothing.

## [0.2.1] - 2026-10-18

### Added
- **A notice when the keychain keeps the key back.** If macOS does not hand
  Tamio its master key (the "wants to use your confidential information"
  prompt denied, or a differently signed copy of Tamio), the sidebar says so
  and what to do, instead of the app looking empty; nothing is written until
  the key is back.

### Changed
- **Session rows in the sidebar start with the server's name.** The server
  symbol before it is gone, so a long name has the room; the whole name is in
  the row's tooltip.

### Fixed
- **Home's first card spans the page.** With no server saved yet, the card
  stopped at 640 points and left the rest of the page empty.

## [0.2.0] - 2026-10-18

### Added
- **A snippets panel beside every terminal.** The toolbar's Snippets button
  (⌥⌘S) opens a panel of the saved snippets: a click types one at the prompt
  and runs it, and its menu inserts it without running, copies it or edits
  it. New snippets can be made there too.
- **Paste protection asks first.** With Paste protection on (Settings ›
  Mouse & Clipboard), pasting text with line breaks or control characters
  into a terminal shows the text and asks before pasting it; before, it was
  pasted at once.
- **VoiceOver reads the sidebar and the server cards.** Every sidebar row and
  every card on Home has a name and can be pressed.

### Changed
- **Tamio is a native Mac app.** It is built on AppKit instead of Mac
  Catalyst: the toolbar, sheets, alerts, open panels, menus and the menu bar
  item are the Mac's own, the update window is Sparkle's, and the app is one
  bundle without a plugin. Servers, identities, snippets, settings and the
  master key carry over.
- **The changelog is organised by kind of change.** Added, Changed, Fixed and
  Removed, as in Keep a Changelog, instead of by area of the app; the update
  window shows the same.
- **Terminal pages end level with the sidebar's Settings row,** with the
  connection line in a slim strip under the terminal; Home's inspector ends
  on the same line.
- **Terminal text keeps its distance from the edges.** Every terminal, the
  batch run sheet's included, starts with 12 points of padding at the sides
  and 10 above and below, instead of Ghostty's 2; Settings › Window › Padding
  still sets it.

### Fixed
- **The batch run sheet shows a server as done the moment it finishes.** It
  stopped redrawing once the last server finished, so the count and the
  states stayed stale until something else redrew it.
- **The batch run sheet's output no longer sits in a dark frame** in light
  mode; the terminal draws its own background.

### Removed
- **The Recent settings** (remember recent servers, number to keep, Quick
  Connect commands): nothing on the Mac showed recent servers, so the
  switches changed nothing.
- **Hide the mouse while typing**, from Terminal › Mouse & Clipboard: the
  embedded terminal never hid it.

## [0.1.4] - 2026-10-18

### Changed
- **The group badge follows the server name** in the server list, so every
  name starts at the same edge.
- **The window cannot be made smaller than 960 by 640 points.** One restored
  smaller grows to that, so the sidebar's Settings row is never cut off.

### Fixed
- **The sidebar's collapse button no longer drops to a second row, and the
  server cards no longer flicker.** Catalyst dropped the window's toolbar
  whenever the window sat exactly at the content's minimum size, and the app
  then rebuilt its pages twenty times trying to get it back, which faded every
  card in again each time. Neither happens now.
- **A server whose connection died while the Mac slept keeps its readings.**
  Its card no longer blanks; it is reconnected within a second.
- **The update window shows release notes as text,** not as HTML markup.

## [0.1.3] - 2026-10-18

### Added
- **Tamio installs with Homebrew:** `brew install --cask owo-network/brew/tamio`.

### Fixed
- **Agent activity never cuts a command off.** A short command shows whole; a
  longer one, or a task's steps, shows behind a click.

## [0.1.2] - 2026-10-18

### Added
- **A server with several terminals lists each one in the sidebar,** under the
  server. Right-click a session to duplicate a terminal, reconnect or close it.
- **Hidden files can be shown or hidden,** in Settings › General › Files or a
  pane's Actions menu. They are hidden unless you turn them on.

### Changed
- **A server's Files pane opens in the home folder** of the user Tamio signs
  in as, not at the root of the disk.
- **Containers and processes show their last reading at once** and refresh
  behind it; containers list before their figures arrive.
- **Disks leave out system mounts:** container layers, snaps, memory
  filesystems, Time Machine snapshots and the system's own volumes, and each
  disk shows once.
- **The panel names its server on a row of its own.**

### Fixed
- **Files can be left again.** The Terminal · Files · Monitor switcher is on
  the Files page too; it had gone missing there.
- **A click on a server card shows its server at once,** and the cards no
  longer stutter as the panel opens.

### Removed
- **The tab bar above the terminal.** The sidebar lists the terminals instead.
- **The built-in editor.**

## [0.1.1] - 2026-10-18

The first release of Tamio, an SSH client for the Mac.

### Added
- **Servers.** New Server is a dialog: address, label, group, tags, username
  and port, then a password or an SSH key. An empty username signs in as
  `root`. The server list shows each server's group as a badge, with live CPU,
  memory, disk and network.
- **Identities.** Paste a key, load it from a file, or generate an Ed25519 key.
  A private key is never shown again once saved.
- **Home.** A card for every server with live CPU, MEM and DISK, the operating
  system's logo, and a country flag for labels such as `JP Tokyo`. Select a
  card for its details: overview, processes, containers and agent activity.
  Search and New Server sit in the toolbar.
- **Files.** Two panes, this Mac and the server, each switchable to any
  server. Drag files between the panes or from Finder to copy them; folders go
  whole. Drag a file from a server to Finder to download it. Transfers run in a
  queue with progress, speed, time left, cancel and retry, and a notification
  tells you when one ends while Tamio is in the background.
- **Agents (MCP).** Claude Code, Codex and other MCP clients can list your
  servers and their live status, and, once you approve, run commands and
  manage servers, keys, snippets and port forwards. Agents never see passwords
  or private keys. What agents do is recorded per server, under the server's
  Activity: an agent names the task each step serves ("Install nginx"), and
  all the steps of a task are one entry, with each step and its result under
  it. Settings › MCP turns the server on or off, sets up Claude Code, Codex and
  the Tamio skill, and filters the activity by server.
- **Approvals once, for an hour, or always,** for agents that work alone while
  you are away. Always-allowed agents are listed in Settings › MCP, where they
  can be revoked.
- **iCloud sync, on unless you turn it off,** so what agents did on your
  servers is not lost with a Mac. Servers, identities, snippets, port forwards
  and known host keys stay the same on all your Macs, end-to-end encrypted
  under a passphrase only your devices know. Tamio makes it and keeps it in
  iCloud Keychain; Settings shows it for a device without iCloud Keychain.
  Agent activity from every Mac is kept together.
- **Updates itself.** A new version shows at the bottom of the sidebar, with
  its release notes in the update window.
- **A new icon:** a glass terminal window, its prompt followed by an agent's
  typing dots, in front of the servers it works on.

### Changed
- **Switching between light and dark is smooth.**
- **Settings never squeeze a title into a narrow column:** a wide control moves
  under its title instead.
