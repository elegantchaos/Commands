// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands

/// Resets the centre's count after asking, as `ClearCommand` does, but returns nothing.
struct ClearQuietlyCommand: CommandWithConfirmation {
  /// The command's identity.
  let id = "clear.quietly"

  /// Asks what `ClearCommand` asks.
  func confirmation(centre: CountingCentre) -> CommandConfirmation? {
    ClearCommand().confirmation(centre: centre)
  }

  /// Available when `ClearCommand` is.
  func availability(centre: CountingCentre) -> CommandAvailability {
    ClearCommand().availability(centre: centre)
  }

  /// Clears the count.
  func perform(centre: CountingCentre) async throws {
    _ = try await ClearCommand().perform(centre: centre)
  }
}
