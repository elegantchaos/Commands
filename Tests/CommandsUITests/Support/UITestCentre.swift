// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 21/04/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands

/// Test command centre used to exercise `CommandsUI` helper behavior without rendering views.
@MainActor
final class UITestCentre: CommandCentre {
  /// Command identifiers currently considered to be running.
  var runningCommandIDs: Set<String> = []

  /// Command identifiers performed through platform UI adapters.
  var performedCommandIDs: [String] = []

  /// Returns whether the supplied command is marked as running.
  func isRunning<C: Command>(_ command: C) -> Bool where C.Centre == UITestCentre {
    runningCommandIDs.contains(command.id)
  }
}
