// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 02/10/2025.
//  Copyright © 2025 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Foundation
import Logger

/// Shared log channel for command execution diagnostics.
public let commandChannel = Channel("Commands")

/// Describes an action that a matching command centre can evaluate and perform.
///
/// Commands encapsulate availability and execution separately so callers can
/// decide whether to show, disable, or hide a command before invoking it.
@MainActor
public protocol Command<Centre> {
  /// The CommandCentre type that can perform this command.
  associatedtype Centre: CommandCentre

  /// The type of result returned when the command is performed.
  associatedtype Output

  /// A unique identifier for the command.
  var id: String { get }

  /// Determine whether the command is enabled, disabled, or hidden.
  func availability(centre: Centre) -> CommandAvailability

  /// What to ask the user before performing the command, or nil to perform it without asking.
  ///
  /// Whatever offers the command to the user asks this before performing it. A command centre does
  /// not ask, so code that performs a command directly has already decided to go ahead.
  func confirmation(centre: Centre) -> CommandConfirmation?

  /// Performs the command using the given command centre.
  func perform(centre: Centre) async throws -> Output
}

/// Default implementations for `Command`.
@MainActor
extension Command {
  /// By default, commands are always enabled.
  public func availability(centre: Centre) -> CommandAvailability { .enabled }

  /// By default, no confirmation is required.
  public func confirmation(centre: Centre) -> CommandConfirmation? { nil }
}
