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
/// A `CommandWithConfirmation` is performed only once the user has agreed to it, as with a command
/// button. Implement `confirm(_:)` to ask some other way.
public protocol CommandIntent: AppIntent {
  /// The type of command the intent performs.
  associatedtype PerformedCommand: Command

  /// The command to perform, made from the intent's parameters.
  @MainActor func command() async throws -> PerformedCommand

  /// The centre to perform the command with, once it is ready.
  @MainActor func commandCentre() async throws -> PerformedCommand.Centre

  /// Asks the user to confirm the command, returning only if they agree.
  ///
  /// By default this asks through Shortcuts or Siri. It throws when the user declines, and when
  /// there is no way to ask, so the command is not performed.
  @MainActor func confirm(_ confirmation: CommandConfirmation) async throws
}

extension CommandIntent {
  /// Asks through the system, with the confirmation's own wording.
  @MainActor public func confirm(_ confirmation: CommandConfirmation) async throws {
    try await requestConfirmation(
      actionName: .custom(
        acceptLabel: "\(confirmation.confirm)", acceptAlternatives: [],
        denyLabel: "\(confirmation.cancel)", denyAlternatives: []),
      dialog: IntentDialog("\(confirmation.title)\n\(confirmation.message)")
    )
  }

  /// Performs the command, asking first when it declares a confirmation, and returns its output.
  ///
  /// Throws `CommandError.commandUnavailable` when the command cannot be performed now. The user
  /// is not asked about such a command, and the centre checks again after they have answered,
  /// because the application can change while they decide.
  @MainActor public func performCommand() async throws -> PerformedCommand.Output {
    let centre = try await commandCentre()
    let command = try await command()
    let confirming = command as? any CommandWithConfirmation<PerformedCommand.Centre>
    if let confirmation = confirming?.confirmation(centre: centre) {
      guard centre.availability(command) == .enabled else { throw CommandError.commandUnavailable }
      try await confirm(confirmation)
    }
    return try await centre.perform(command)
  }
}

extension CommandIntent where PerformedCommand.Output == Void {
  /// Performs the command.
  @MainActor public func perform() async throws -> some IntentResult {
    try await performCommand()
    return .result()
  }
}
