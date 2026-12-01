// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 01/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Foundation

/// The command an open importer will perform, captured when the importer opens.
///
/// Capturing the command means a file chosen in the importer goes to the command the user
/// opened it for, even if the control's command changes while the importer is open.
struct ImporterSession<C: ImporterCommand> {
  /// The command captured when the importer opened, until it completes or is cancelled.
  private var command: C?

  /// Captures the command the importer is opening for.
  mutating func open(_ command: C) {
    self.command = command
  }

  /// Returns the captured command carrying the importer's result, or nil when no importer is
  /// open, and forgets it.
  @MainActor mutating func complete(with result: Result<[URL], any Error>) -> C? {
    guard var completed = command else { return nil }
    command = nil
    switch result {
    case .success(let urls):
      completed.state = .chosen(urls)
    case .failure(let error):
      completed.state = .error(error)
    }
    return completed
  }

  /// Forgets the captured command, as the importer was dismissed without a choice.
  mutating func cancel() {
    command = nil
  }
}
