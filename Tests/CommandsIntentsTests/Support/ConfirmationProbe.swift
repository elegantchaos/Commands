// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands

/// Answers an intent's confirmation in place of the user, and records what was asked.
@MainActor
final class ConfirmationProbe {
  /// The titles of the confirmations asked for, in order.
  var titles: [String] = []

  /// What happens when the confirmation is asked for. Throws to decline.
  let answer: @MainActor () throws -> Void

  /// Creates a probe that agrees, or does what `answer` does.
  init(answer: @escaping @MainActor () throws -> Void = {}) {
    self.answer = answer
  }

  /// Records the confirmation and answers it.
  func confirm(_ confirmation: CommandConfirmation) throws {
    titles.append(confirmation.title)
    try answer()
  }
}
