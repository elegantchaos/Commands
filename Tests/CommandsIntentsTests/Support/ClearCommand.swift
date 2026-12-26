// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands

/// Resets the centre's count and returns what it was, after asking.
///
/// It is available only when there is something to clear.
struct ClearCommand: CommandWithConfirmation {
  /// The command's identity.
  let id = "clear"

  /// Enabled when the count is not zero.
  func availability(centre: CountingCentre) -> CommandAvailability {
    centre.count > 0 ? .enabled : .disabled
  }

  /// Asks before clearing, naming how many will go.
  func confirmation(centre: CountingCentre) -> CommandConfirmation? {
    CommandConfirmation(
      title: "Clear \(centre.count)?", cancel: "Cancel", message: "They will go.", confirm: "Clear")
  }

  /// Clears the count.
  func perform(centre: CountingCentre) async throws -> Int {
    defer { centre.count = 0 }
    centre.clears += 1
    return centre.count
  }
}
