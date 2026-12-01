# 2026-12-01 — Review fixes for controls, History, importers and dynamic buttons

## Summary

Worked through findings 8, 9, 10, 14 and 15, and the reassessment's third finding, from `Extras/Reviews/2026-11-27-commands-full-review.md`, one commit each.

- **Control identity and previews (14).** `CommandButton` and the toolbar helpers store the label they build from the command instead of an escaping builder. The example's `UndoManagerButtons` copies the undo manager's state when it reports a change, instead of replacing both buttons with `.id(changeCount)`, so focus survives. `CommandControlPreviews.swift` adds previews of command buttons in each availability and of the History buttons.
- **Tests and declarations (15).** The CommandsUI test grab-bag is split into one file per type under test, with a shared `UITestCentre`. Negated expectations are written `== false`, the shortcut constants and type aliases are documented, `HistoryServiceError` has its own file, and the example's UndoManager commands depend only on the protocols they use.
- **History buttons offered steps the service would refuse (8).** `HistoryService.undoAvailability` and `redoAvailability` combine the pending entry with the active operation and running forward commands, and the History buttons use them. The docs now say that undo or redo requested during forward work is rejected; they used to say it waits.
- **Hidden toolbar items and silent running (reassessment 3).** The toolbar helper uses `ToolbarContent.hidden(_:)` on iOS and visionOS 26.4, and tvOS and watchOS 27.2, with a fallback for older systems. `CommandAvailability.isHidden` covers `.hidden` and `.runningSilently`, and every control, History availability and the UIKit menu attributes use it, so a hidden command stays hidden while it runs.
- **Importers performed a stale command (9).** An importer captures its command when it opens, in a small `ImporterSession`, so a parent that changes the command does not change what the choice is given to. The context-menu API now takes one `Binding<C?>` request, shared by `importerButton(_:request:)` and `ImporterCommandModifier(request:centre:)`, so the two can no longer name different commands, and one modifier can serve many menus. This is a source-breaking change to both. The importer controls are unavailable on watchOS and tvOS.
- **A long press could swallow the next tap (10).** On iOS, a long press dragged off the dynamic button set its suppression flag and nothing cleared it, so the next tap did nothing. The flag is now also cleared when the finger lifts after a long press, by a long press sequenced before a drag. Clearing it as a press begins, with `onLongPressGesture(onPressingChanged:)`, an `onChanged` handler or a zero-length long press, stopped the button receiving any taps inside a form, so that approach was dropped. The resolved variant's availability is checked before it asks for confirmation.
- **Package strings.** The History labels and the stock confirmation use the catalog's generated symbols, such as `.actionUndo(action:)` and `.confirmationDefaultCancel`. SwiftPM generates symbols only for manually managed entries, so the three confirmation strings, which had been extracted from code, are now marked manual. The two formatted History entries have translator comments. The undo and redo labels cannot be replaced by a client yet.

## Example

The bench has a Dynamic page, whose button records the trigger that chose its command, with a confirming secondary variant that a switch disables. Both #10 bugs were reproduced there on the iOS 27.2 simulator before the fix. Two iOS UI tests cover them, and both fail against the previous `DynamicCommandButton`.

## Validation

`agt validate --target Commands` passes on macOS after each change. The example builds for macOS and iOS, CommandsUI builds for the watchOS simulator, and the new Dynamic UI tests pass on iOS. On the simulator, iOS toolbars now omit hidden items, and both importer paths import, with the context menu's confirmation counting the chosen file.
