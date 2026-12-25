// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import AppIntents
import Commands
import CommandsIntents

/// Performs `CountCommand` with the default implementation.
struct CountIntent: CommandIntent {
  /// The title shown in Shortcuts.
  static let title: LocalizedStringResource = "Count"

  /// The centre under test.
  var centre = CountingCentre()

  /// Whether the command can be performed.
  var isEnabled = true

  /// The command to perform.
  func command() -> CountCommand { CountCommand(isEnabled: isEnabled) }

  /// The centre under test.
  func commandCentre() -> CountingCentre { centre }
}
