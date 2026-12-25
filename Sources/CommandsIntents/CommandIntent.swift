// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import AppIntents
import Commands

/// An App Intent that performs a command, so Shortcuts, Siri and widgets run the same code, with
/// the same availability rules, as the application's own controls.
///
/// Give the intent a title and parameters as usual, then say which command to perform and where:
///
/// ```swift
/// struct ArchiveIntent: CommandIntent {
///   static let title: LocalizedStringResource = "Archive Notes"
///
///   func command() -> ArchiveCommand<AppEngine> { ArchiveCommand() }
///
///   func commandCentre() async throws -> AppEngine { try await runningEngine() }
/// }
/// ```
///
/// An intent whose command returns nothing needs no more than that. When the command has output,
/// implement `perform()` and return what `performCommand()` gives you as the intent's result.
///
/// The intent does not present the command's confirmation, which belongs to `CommandsUI`. An
/// intent that needs one calls `requestConfirmation` in its own `perform()`.
public protocol CommandIntent: AppIntent {
  /// The type of command the intent performs.
  associatedtype PerformedCommand: Command

  /// The command to perform, made from the intent's parameters.
  @MainActor func command() async throws -> PerformedCommand

  /// The centre to perform the command with, once it is ready.
  @MainActor func commandCentre() async throws -> PerformedCommand.Centre
}

extension CommandIntent {
  /// Performs the command and returns its output.
  ///
  /// Throws `CommandError.commandUnavailable` when the command cannot be performed now.
  @MainActor public func performCommand() async throws -> PerformedCommand.Output {
    try await commandCentre().perform(command())
  }
}

extension CommandIntent where PerformedCommand.Output == Void {
  /// Performs the command.
  @MainActor public func perform() async throws -> some IntentResult {
    try await performCommand()
    return .result()
  }
}
