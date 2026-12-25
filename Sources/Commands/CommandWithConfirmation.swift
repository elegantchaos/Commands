// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

/// A command that can ask the user to confirm it before it is performed.
///
/// Whatever offers the command to the user asks first: the controls and menus in `CommandsUI`, and
/// the intents in `CommandsIntents`. A command centre does not ask, so code that performs a command
/// directly has already decided to go ahead.
///
/// `CommandWithUI` includes this protocol. Adopt it beside the command itself when the command is
/// also offered without `CommandsUI`, as by an App Intent in an extension, because a confirmation
/// declared with the interface is not known there.
@MainActor
public protocol CommandWithConfirmation<Centre>: Command {
  /// What to ask before performing the command, or nil to perform this one without asking.
  func confirmation(centre: Centre) -> CommandConfirmation?
}
