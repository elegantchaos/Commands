// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands

/// Adds one to the centre's count and returns it.
struct CountAndReturnCommand: Command {
  /// The command's identity.
  let id = "count.return"

  /// Counts and returns the count.
  func perform(centre: CountingCentre) async throws -> Int {
    centre.count += 1
    return centre.count
  }
}
