# Example

The example app is a bench for Commands' SwiftUI controls. Each page shows command controls in one of the places they are used, with commands whose availability is fixed or changes on a timer, so the controls' behaviour can be checked as the package changes.

## Pages

- **Toolbar:** five commands placed with `toolbarItem(_:)`: always enabled, always hidden, switching between enabled and disabled, switching between enabled and hidden, and one with a custom label. Two switches toggle the changing ones every 1.5 seconds, independently.
- **Lists and Menus:** a list and a menu with a hidden command between two enabled ones, beside the same containers without it.
- **Confirmation:** a Clear Items command that asks for confirmation, as a button with its own dialog, as a menu item whose alert the window's `CommandsHost` presents, and as a button that skips confirmation. The Edit menu has Clear Items too, confirmed by the host.
- **Import:** importer commands in a button, in a button that asks to confirm the chosen files, and in a context menu, whose importer sheet is attached to the view that owns the menu. The page lists the files last imported.
- **Dynamic:** a `dynamicButton` whose command records the trigger that chose it: a tap or click performs the primary variant, and a long press, or a Command-click on macOS, the secondary one, which asks for confirmation. A switch disables the secondary variant. The page shows the last trigger and how many times the command has run.
- **UndoManager:** commands that register their undo actions with the window's `UndoManager`, beside a text field and a text editor. Typing in the editor and the commands undo in the order they happened; on macOS, the text field keeps its own undo stack while it is being edited, so its typing undoes first.
- **History:** a command that undoes through the centre's own `HistoryService`, with Undo and Redo buttons named after the command, and the history stack.

The Edit menu also has two enabled commands with a hidden one between them, and one that switches between enabled and hidden.

## Automated Checks

`ExampleUITests` checks, on macOS, that a hidden command adds no list row, menu item, Edit menu item or toolbar button, that a toolbar button follows its command between enabled and disabled, that a toolbar button for a command that switches to hidden disappears, and that a custom toolbar label is shown. It also checks the order in which typing and commands undo on the UndoManager page; the text field's check is an expected failure. On every platform, it performs, undoes and redoes a command on the UndoManager and History pages, and checks each way the Confirmation page asks before clearing. On iOS, it checks that a long press dragged off the dynamic button does not swallow the next tap, and that a long press does not ask to confirm a disabled secondary variant. Run them with the Example scheme's default test plan.

On macOS the UI tests take over the screen, so run them on a machine or VM that nobody is using. The scheme's "Full Validation" test plan runs only the package's unit tests, and is the one `agt validate --full` uses; it does not run these UI tests.

## Manual Checks

Flicker cannot be detected by a test. On macOS, after a change to the controls:

1. On the Toolbar page, turn on only "Toggle enabled". Only Tool Toggling should change; if any other item, including the sidebar button, redraws, the toolbar is flickering.
2. Turn on "Toggle visible". The toolbar should resize as Tool Appearing comes and goes, with no gap where Tool Hidden would be.
3. Check that toolbar buttons show their tooltips, and that the Edit menu's commands show no gap for the hidden one.

The importers cannot be tested automatically, because UI tests cannot drive the system file picker. On the Import page, on macOS and iOS:

1. Import Files: choose some files. They are listed, with no confirmation.
2. Import and Confirm: choose a file. A confirmation appears after the picker closes; accepting it lists the file.
3. Right-click or long-press the box and choose Import from Menu, then choose a file. A confirmation appears; cancelling it leaves the list unchanged.
