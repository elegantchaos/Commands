// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import AppIntents
import Commands
import CommandsIntents

/// Performs `ClearCommand` and passes its output on, answering its confirmation with a probe.
struct ClearIntent: CommandIntent {
  /// The title shown in Shortcuts.
  static let title: LocalizedStringResource = "Clear"

  /// The centre under test.
  var centre = CountingCentre()

  /// Answers the confirmation, or nil to agree.
  var probe: ConfirmationProbe?

  /// The command to perform.
  func command() -> ClearCommand { ClearCommand() }

  /// The centre under test.
  func commandCentre() -> CountingCentre { centre }

  /// Asks the probe.
  func confirm(_ confirmation: CommandConfirmation) async throws {
    try probe?.confirm(confirmation)
  }

  /// Returns the command's output as the intent's value.
  func perform() async throws -> some IntentResult & ReturnsValue<Int> {
    .result(value: try await performCommand())
  }
}
