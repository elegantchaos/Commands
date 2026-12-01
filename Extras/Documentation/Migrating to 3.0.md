# Migrating to 3.0

Commands 3.0 renames several types and members, replaces the reversal API of undo history, changes how confirmation and importers are presented, and adds undo through Foundation's `UndoManager`. This guide lists what an app using 2.5 needs to change. The toolchain and dependency requirements are unchanged: Swift 6.4 and Logger 3.

## Names

| 2.5 | 3.0 |
| --- | --- |
| `Command.ResultType` | `Command.Output` |
| `CommandsHost(commander:)` | `CommandsHost(centre:)` |
| `InheritedCommander` | `InheritedCentre` |
| `CommandButton(command:commander:)` | `CommandButton(command:centre:)` |
| `UndoableCommandCentre` | `CommandCentreWithHistory` |
| `undoService` | `historyService` |
| `UndoService` | `HistoryService` |
| `UndoServiceError` | `HistoryServiceError` |
| `UndoCommandButton(undoService:)` | `HistoryUndoButton(historyService:)` |
| `RedoCommandButton(undoService:)` | `HistoryRedoButton(historyService:)` |
| `undoButton()`, `redoButton()` | `historyUndoButton()`, `historyRedoButton()` |
| `confirmableButton(_:)` | `button(_:)` |
| `confirmableToolbarItem(_:)` | `toolbarItem(_:)` |

The generic parameters that name a command centre are called `Centre` throughout CommandsUI, which matters only where code spells out those types.

`confirmableButton(_:)` and `confirmableToolbarItem(_:)` already behaved like `button(_:)` and `toolbarItem(_:)`: a command asks for confirmation by returning one from `confirmation(centre:)`, whichever control shows it.

## Undo history

Commands no longer return type-erased reversals. A command that can be undone adopts `CommandWithHistory` and returns the command that reverses it:

```swift
// 2.5
func reversal(centre: C) -> (any CommandReversal)? {
  CommandReversalAdapter(command: RestoreSessionCommand(), centre: centre)
}

// 3.0
extension SignOutCommand: CommandWithHistory where C: CommandCentreWithHistory {
  func reversal(centre: C) -> RestoreSessionCommand<C>? {
    RestoreSessionCommand()
  }
}
```

- `Command.reversal(centre:)`, `CommandReversal`, `CommandReversalAdapter`, `CommandReversalWithUI` and `CommandReversalAdapterWithUI` are gone. Commands that change nothing reversible need no changes.
- When a command and its reversal name each other, declare `Centre` and `Output` explicitly on one of them; Swift cannot infer their associated types.
- `HistoryService.nextUndo` and `nextRedo` are `HistoryEntry` values. An entry's `action` is the command that made the step, which undo and redo controls show, such as "Undo Increment".
- `recordUndo(_:)` is now `recordUndo(_:of:centre:)`, taking the reversal, the action that names the step, and its centre. It throws `HistoryServiceError.historyOperationInProgress` while an undo or redo is in progress.
- `CommandCentreWithHistory` is class-only. History entries hold their centre weakly, so a centre's history no longer keeps it alive; an entry whose centre has gone is disabled.

## Execution

- A centre's `perform` now refuses a command that `isRunning` reports as running, throwing `CommandError.commandUnavailable`, as `availability(_:)` already reported.

## Availability

- `CommandAvailability.runningSilently` now hides a command's controls, as `.hidden` does, in SwiftUI controls, toolbars and UIKit menus. It used to disable them. `CommandAvailability.isHidden` is true for both; use it in place of comparing with `.hidden`.
- Toolbar items for hidden commands are now left out on iOS and visionOS 26.4, and tvOS and watchOS 27.2, as well as macOS. Earlier systems still show an empty item.
- The History buttons follow `HistoryService.undoAvailability` and `redoAvailability`, so they are disabled while a forward command runs. Undo and redo requested then are rejected with `HistoryServiceError.forwardCommandInProgress`.

## Confirmation

- `CommandPresenter.accept()` and `cancel()` take the request they act on: `accept(_:)` and `cancel(_:)`, passing the `PendingConfirmation` being shown. A call for any other request is ignored, and `confirm(_:perform:)` refuses a new request while one is shown. Only a custom host that drives a presenter itself needs to change; `CommandsHost` already does this.
- File importers and UIKit menu commands now ask for a command's confirmation, as buttons do. An importer asks after the user has chosen. `CommandCentreDelegate` asks through its `commandPresenter` when one is set, and otherwise shows an alert; override `confirm(_:perform:)` to present it differently.

## Importers

A context-menu importer now shares one optional binding between the menu's button and the modifier, which holds the command whose importer should show:

```swift
// 2.5
@State private var isImporting = false
@State private var importCommand = ImportCommand()

.contextMenu { centre.importerButton(importCommand, isShowingImportSheet: $isImporting) }
.modifier(ImporterCommandModifier(isShowing: $isImporting, command: $importCommand, centre: centre))

// 3.0
@State private var importRequest: ImportCommand?

.contextMenu { centre.importerButton(ImportCommand(), request: $importRequest) }
.modifier(ImporterCommandModifier(request: $importRequest, centre: centre))
```

- `ImporterCommandShowButton(command:centre:isShowingImportSheet:)` is `ImporterCommandShowButton(command:centre:request:)`.
- An importer performs the command it was opened for, even if the control's command changes while the picker is showing.
- `importer(_:role:)`, `importerButton(_:request:)`, `ImporterCommandShowButton` and `ImporterCommandModifier` are unavailable on watchOS and tvOS, which have no file importer. `ImporterCommand` itself is still available.

## UI metadata

- The default `help(centre:)` returns nil when the command's bundle has no `"<id>.help"` entry. It used to return the key itself, which showed in tooltips. Commands that provide help, or override `help(centre:)`, are unaffected.

## Undo through UndoManager

3.0 adds a second way to undo: `CommandWithUndo` and `CommandCentreWithUndo` register each synchronous command's inverse with an `UndoManager`, sharing the system undo stack and Edit menu. See the [Commands README](../../Sources/Commands/README.md#undo-support) for when to use it and how. Commands hold their undo manager in a `weak var`.
