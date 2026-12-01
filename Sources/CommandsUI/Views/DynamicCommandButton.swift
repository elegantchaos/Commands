// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 13/03/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import SwiftUI

#if os(macOS)
  import AppKit
#endif

/// Button that resolves a dynamic command trigger at activation time.
@MainActor
struct DynamicCommandButton<Centre: CommandCentre, Wrapped: CommandWithUI, Content: View>: View
where Wrapped.Centre == Centre {
  /// Command centre that executes the resolved command.
  let centre: Centre

  /// Optional role for the button.
  let role: ButtonRole?

  /// Closure that builds a concrete command for a resolved trigger.
  let command: @MainActor (CommandTrigger) -> Wrapped

  /// Content displayed inside the button.
  let content: Content

  /// Where the button presents the resolved command's confirmation, or nil to use the environment's.
  var confirmation: CommandConfirmationMode?

  /// Confirms before performing, when the resolved command declares a confirmation.
  private let confirmationState = CommandConfirmationState()

  /// Whether the current press has performed the secondary command, so the button's own action,
  /// if it follows when the press ends on the button, should not also perform the primary one.
  ///
  /// The button's action clears it, and so does the end of a long press, after the button has
  /// had its chance to act, so a press that ends away from the button cannot swallow the next
  /// tap. Nothing clears it as a press begins: a gesture that acts at touch-down stops the button
  /// receiving taps inside a list or form.
  @State private var suppressPrimaryAction = false

  var body: some View {
    let primaryCommand = command(.primary)
    let availability = centre.availability(primaryCommand)

    baseButton
      // TODO: Track the current dynamic trigger in view state so macOS can use
      // modifier changes to update availability, help, and shortcut ahead of the
      // click. That likely means monitoring key and mouse modifier events and
      // refreshing a stored CommandTrigger as the pointer focus changes. iOS still
      // cannot predict tap vs long-press up front, so its disabled state will
      // remain primary-trigger based unless the UI is split into distinct controls.
      .commandLocalConfirmation(confirmationState)
      .commandPresentation(
        availability: availability,
        help: primaryCommand.help(centre: centre),
        shortcut: primaryCommand.shortcut
      )
  }

  /// Performs the wrapped command for the supplied trigger, if it is enabled.
  ///
  /// The button's presentation follows the primary command, so the command resolved for another
  /// trigger is checked here, before it asks for confirmation.
  private func performWrappedCommand(_ trigger: CommandTrigger) {
    let resolved = command(trigger)
    guard centre.availability(resolved) == .enabled else { return }
    confirmationState.request(
      resolved.confirmation(centre: centre), mode: confirmation
    ) { [centre] in
      centre.performWithoutWaiting(resolved)
    }
  }

  @ViewBuilder
  private var baseButton: some View {
    #if os(macOS)
      Button(role: role, action: { performWrappedCommand(currentTrigger) }, label: { content })
    #elseif os(iOS)
      Button(role: role, action: performPrimaryAction) {
        content
      }
      .simultaneousGesture(
        LongPressGesture().onEnded { _ in
          suppressPrimaryAction = true
          performWrappedCommand(.secondary)
        }
      )
      .simultaneousGesture(
        // Ends when the finger lifts after a long press, wherever it lifts.
        LongPressGesture().sequenced(before: DragGesture(minimumDistance: 0)).onEnded { _ in
          Task { @MainActor in suppressPrimaryAction = false }
        }
      )
    #else
      Button(role: role, action: { performWrappedCommand(.primary) }, label: { content })
    #endif
  }

  #if os(macOS)
    /// Maps the current macOS modifier state to an abstract command trigger.
    private var currentTrigger: CommandTrigger {
      guard let event = NSApp.currentEvent else {
        return .primary
      }

      switch event.type {
      case .leftMouseDown, .leftMouseUp, .rightMouseDown, .rightMouseUp, .otherMouseDown,
        .otherMouseUp:
        break
      default:
        return .primary
      }

      let modifiers = event.modifierFlags
      if modifiers.contains(.command) {
        return .secondary
      }
      if modifiers.contains(.option) {
        return .tertiary
      }
      return .primary
    }
  #endif

  #if os(iOS)
    /// Performs the primary iOS action unless the press already performed the secondary one.
    private func performPrimaryAction() {
      if suppressPrimaryAction {
        suppressPrimaryAction = false
      } else {
        performWrappedCommand(.primary)
      }
    }
  #endif
}
