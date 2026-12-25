// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands

/// Adds one to the centre's count.
struct CountCommand: Command {
  /// The command's identity.
  let id = "count"

  /// Whether the command can be performed.
  let isEnabled: Bool

  /// Disabled when the test asks for that.
  func availability(centre: CountingCentre) -> CommandAvailability {
    isEnabled ? .enabled : .disabled
  }

  /// Counts.
  func perform(centre: CountingCentre) async throws {
    centre.count += 1
  }
}
