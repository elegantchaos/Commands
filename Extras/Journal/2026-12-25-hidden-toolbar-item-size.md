# 2026-12-25 — Give hidden toolbar items a size

A macOS application whose toolbar holds a hidden command logged this at every launch:

> `<SwiftUI.AppKitToolbarItem>` view was automatically measured but had an ambiguous height or width and the view's frame size had a zero height or width.

`CommandToolbarItem` hides its item with `ToolbarContent.hidden(_:)`, but AppKit still measures the item's view. That view is the fixed stack from [Stable command control identity](2026-10-16-stable-command-control-identity.md), which is empty while its command is hidden.

`CommandToolbarButton` now gives the stack a minimum size of one point while the command is hidden. The size is set through modifier values, so the stack keeps its identity when availability changes.

## Validation

Found in AppTemplate, whose settings command is hidden on macOS. Its warning also went away when the item was removed, and when the command was made visible, which ties it to the hidden item. With this change the application launched twice without the warning. `agt validate --target CommandsUI` passes. There is no automated test, because the warning only comes from AppKit laying out a real toolbar. A command changing between hidden and visible while the application runs was not tried.
