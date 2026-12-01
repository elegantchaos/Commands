// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 01/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import CommandsUI
import Icons

/// Records the trigger that ran it, so the Dynamic page can show which variant a gesture chose.
///
/// The secondary variant asks for confirmation, and can be disabled from the page.
struct RecordTriggerCommand<Centre: BenchItemsProvider>: CommandWithUI {
  /// The trigger the command was resolved for.
  let trigger: CommandTrigger

  /// Stable identifier for the command and its variant.
  var id: String { "com.elegantchaos.commands.bench.record.\(trigger.rawValue)" }

  /// The name shown on the command's button.
  func name(centre: Centre) -> String { "Record Trigger" }

  /// The icon shown on the command's button.
  func icon(centre: Centre) -> Icon { Icon("hand.tap") }

  /// The bench commands have no help text.
  func help(centre: Centre) -> String? { nil }

  /// The secondary variant follows the page's switch; the others are always enabled.
  func availability(centre: Centre) -> CommandAvailability {
    trigger == .secondary && centre.items.isSecondaryEnabled == false ? .disabled : .enabled
  }

  /// The secondary variant asks first.
  func confirmation(centre: Centre) -> CommandConfirmation? {
    guard trigger == .secondary else { return nil }
    return CommandConfirmation(
      title: "Record the secondary trigger?",
      cancel: "Cancel",
      message: "A long press, or a Command-click on macOS, chose this variant.",
      confirm: "Record"
    )
  }

  /// Records the trigger.
  func perform(centre: Centre) async throws {
    centre.items.lastTrigger = trigger.rawValue
    centre.items.triggerCount += 1
  }
}
