// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands

/// A centre that counts the commands it performs.
@MainActor
final class CountingCentre: CommandCentre {
  /// How many commands have been performed.
  var count = 0

  /// How many times the count has been cleared.
  var clears = 0

  /// Creates a centre that has performed nothing.
  nonisolated init() {}
}
