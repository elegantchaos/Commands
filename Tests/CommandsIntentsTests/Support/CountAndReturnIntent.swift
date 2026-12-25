// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import AppIntents
import Commands
import CommandsIntents

/// Performs `CountAndReturnCommand` and passes its output on.
struct CountAndReturnIntent: CommandIntent {
  /// The title shown in Shortcuts.
  static let title: LocalizedStringResource = "Count And Return"

  /// The centre under test.
  var centre = CountingCentre()

  /// The command to perform.
  func command() -> CountAndReturnCommand { CountAndReturnCommand() }

  /// The centre under test.
  func commandCentre() -> CountingCentre { centre }

  /// Returns the command's output as the intent's value.
  func perform() async throws -> some IntentResult & ReturnsValue<Int> {
    .result(value: try await performCommand())
  }
}
