// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 21/04/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

#if canImport(UIKit) && !os(watchOS)
  import Commands
  import Foundation
  import Icons
  import Testing
  import UIKit

  @testable import CommandsUI

  /// Command used to verify UIKit menu and keyboard-command integration.
  @MainActor
  private struct UIKitBackedCommand: CommandWithUI {
    /// Stable identifier used for dispatch assertions.
    let id = "test.ui.uikit"

    /// Availability exposed through the generated UIKit command.
    var reportedAvailability: CommandAvailability = .enabled

    /// Argument that distinguishes instances sharing the same identifier.
    var payload = ""

    /// Whether the command asks for confirmation before it runs.
    var needsConfirmation = false

    /// Returns a confirmation when the command asks for one.
    func confirmation(centre: UITestCentre) -> CommandConfirmation? {
      needsConfirmation ? defaultConfirmation(centre: centre) : nil
    }

    /// Returns the configured availability.
    func availability(centre: UITestCentre) -> CommandAvailability {
      reportedAvailability
    }

    /// Returns a fixed display name.
    func name(centre: UITestCentre) -> String {
      "UIKit Command"
    }

    /// Returns a fixed SF Symbol.
    func icon(centre: UITestCentre) -> Icon {
      Icon("square.and.pencil")
    }

    /// Returns fixed discoverability help.
    func help(centre: UITestCentre) -> String? {
      "Perform the UIKit command"
    }

    /// Supplies a keyboard shortcut for Catalyst menus.
    var shortcut: CommandShortcut? {
      CommandShortcut("k", modifiers: [.command, .shift])
    }

    /// Records execution in the test centre, with the payload when there is one.
    func perform(centre: UITestCentre) async throws {
      centre.performedCommandIDs.append(payload.isEmpty ? id : "\(id):\(payload)")
    }
  }

  /// UIKit delegate that records confirmation requests instead of showing an alert.
  @MainActor
  private final class ConfirmingDelegate: CommandCentreDelegate {
    /// The actions waiting for confirmation, in the order they were requested.
    var pendingActions: [@MainActor () -> Void] = []

    /// Records the request; a test confirms it by running the stored action.
    override func confirm(
      _ confirmation: CommandConfirmation, perform: @escaping @MainActor () -> Void
    ) {
      pendingActions.append(perform)
    }
  }

  /// Tests for adapting commands to UIKit menus.
  @MainActor
  struct CommandCentreDelegateTests {
    /// Verifies that UIKit commands preserve metadata, execution, and shortcuts where there are any.
    @Test func commandCentreDelegateBuildsAndDispatchesUIKitCommands() async throws {
      let centre = UITestCentre()
      let command = UIKitBackedCommand()
      let delegate = CommandCentreDelegate()

      let generatedCommand = delegate.uiCommand(command, centre: centre)

      #expect(generatedCommand.title == "UIKit Command")
      #expect(generatedCommand.image != nil)
      #expect(generatedCommand.discoverabilityTitle == "Perform the UIKit command")
      #if os(tvOS)
        #expect(!(generatedCommand is UIKeyCommand))
      #else
        let keyCommand = try #require(generatedCommand as? UIKeyCommand)
        #expect(keyCommand.input == "k")
        #expect(keyCommand.modifierFlags == [.command, .shift])
      #endif

      let task = try #require(delegate.performCommand(generatedCommand))
      await task.value
      #expect(centre.performedCommandIDs == [command.id])
    }

    /// Verifies that a UIKit menu command that declares a confirmation runs only once confirmed.
    @Test func commandCentreDelegateConfirmsBeforePerforming() async throws {
      let centre = UITestCentre()
      let delegate = ConfirmingDelegate()
      let generated = delegate.uiCommand(
        UIKitBackedCommand(needsConfirmation: true), centre: centre)

      #expect(delegate.performCommand(generated) == nil)
      #expect(delegate.pendingActions.count == 1)
      #expect(centre.performedCommandIDs.isEmpty)

      delegate.pendingActions.first?()
      try await Task.sleep(for: .milliseconds(50))
      #expect(centre.performedCommandIDs == ["test.ui.uikit"])
    }

    /// Verifies that two live menu items for the same command identifier each run their own command.
    @Test func commandCentreDelegateDispatchesEachItemToItsOwnCommand() async throws {
      let centre = UITestCentre()
      let delegate = CommandCentreDelegate()
      let first = delegate.uiCommand(UIKitBackedCommand(payload: "first"), centre: centre)
      let second = delegate.uiCommand(UIKitBackedCommand(payload: "second"), centre: centre)

      await delegate.performCommand(first)?.value
      await delegate.performCommand(second)?.value

      #expect(centre.performedCommandIDs == ["test.ui.uikit:first", "test.ui.uikit:second"])
    }

    /// Verifies that menu items from before the previous menu rebuild no longer dispatch, while
    /// the latest ones do.
    @Test func commandCentreDelegateDropsItemsFromOlderMenuBuilds() async throws {
      let centre = UITestCentre()
      let delegate = CommandCentreDelegate()
      let old = delegate.uiCommand(UIKitBackedCommand(payload: "old"), centre: centre)
      delegate.menusWillRebuild()
      let previous = delegate.uiCommand(UIKitBackedCommand(payload: "previous"), centre: centre)
      delegate.menusWillRebuild()
      let current = delegate.uiCommand(UIKitBackedCommand(payload: "current"), centre: centre)

      #expect(delegate.performCommand(old) == nil)
      await delegate.performCommand(previous)?.value
      await delegate.performCommand(current)?.value

      #expect(centre.performedCommandIDs == ["test.ui.uikit:previous", "test.ui.uikit:current"])
    }

    /// Verifies that the UIKit menu helper wraps generated commands in an inline menu.
    @Test func commandCentreDelegateBuildsInlineMenus() throws {
      let centre = UITestCentre()
      let command = UIKitBackedCommand()
      let delegate = CommandCentreDelegate()
      let identifier = UIMenu.Identifier("test.ui.menu")

      let menu = delegate.menuForCommand(command, centre: centre, identifier: identifier)

      #expect(menu.identifier == identifier)
      #expect(menu.options.contains(.displayInline))
      #expect(menu.children.count == 1)
      #expect(menu.children.first is UIKeyCommand)
    }

    /// Verifies that command availability is represented by UIKit menu attributes.
    @Test func commandCentreDelegateMapsAvailabilityToMenuAttributes() {
      let centre = UITestCentre()
      let delegate = CommandCentreDelegate()

      let disabled = delegate.uiCommand(
        UIKitBackedCommand(reportedAvailability: .disabled),
        centre: centre
      )
      let hidden = delegate.uiCommand(
        UIKitBackedCommand(reportedAvailability: .hidden),
        centre: centre
      )

      #expect(disabled.attributes.contains(.disabled))
      #expect(hidden.attributes.contains(.hidden))
    }
  }
#endif
