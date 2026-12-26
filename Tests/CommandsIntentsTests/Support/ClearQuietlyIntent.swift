// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import AppIntents
import Commands
import CommandsIntents

/// Performs `ClearQuietlyCommand` with the default implementation, answering its confirmation
/// with a probe.
struct ClearQuietlyIntent: CommandIntent {
  /// The title shown in Shortcuts.
  static let title: LocalizedStringResource = "Clear Quietly"

  /// The centre under test.
  var centre = CountingCentre()

  /// Answers the confirmation, or nil to agree.
  var probe: ConfirmationProbe?

  /// The command to perform.
  func command() -> ClearQuietlyCommand { ClearQuietlyCommand() }

  /// The centre under test.
  func commandCentre() -> CountingCentre { centre }

  /// Asks the probe.
  func confirm(_ confirmation: CommandConfirmation) async throws {
    try probe?.confirm(confirmation)
  }
}
