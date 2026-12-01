// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 17/10/2025.
//  Copyright © 2025 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import Icons
import SwiftUI

#if os(watchOS) || os(tvOS)
  /// Lightweight keyboard shortcut placeholder for platforms that do not surface real shortcuts.
  public struct CommandShortcut {
    /// Creates a no-op shortcut placeholder.
    public init(_ key: CommandKey, modifiers: CommandModifiers = []) {
    }
  }

  /// Cross-platform shortcut modifier representation for watchOS and tvOS builds.
  public struct CommandModifiers: OptionSet, Sendable {
    /// Raw option-set storage.
    public let rawValue: Int

    /// Creates an option set from its raw value.
    public init(rawValue: Int) {
      self.rawValue = rawValue
    }

    /// The Command key.
    public static let command = CommandModifiers(rawValue: 1 << 0)

    /// The Option key.
    public static let option = CommandModifiers(rawValue: 1 << 1)

    /// The Shift key.
    public static let shift = CommandModifiers(rawValue: 1 << 2)

    /// The Control key.
    public static let control = CommandModifiers(rawValue: 1 << 3)
  }

  /// The key of a shortcut, as a string on platforms without keyboard shortcuts.
  public typealias CommandKey = String

#else

  /// A command's keyboard shortcut.
  public typealias CommandShortcut = KeyboardShortcut

  /// The modifier keys of a command's shortcut.
  public typealias CommandModifiers = EventModifiers

  /// The key of a command's shortcut.
  public typealias CommandKey = KeyEquivalent
#endif

/// A command that can be surfaced by a UI.
@MainActor
public protocol CommandWithUI: Command {
  /// The user-visible name of the command.
  func name(centre: Centre) -> String

  /// The icon for the command.
  func icon(centre: Centre) -> Icon

  /// An optional help string for the command.
  /// Can be shown in a tooltip or help menu.
  func help(centre: Centre) -> String?

  /// An optional confirmation dialog to show before performing the command.
  func confirmation(centre: Centre) -> CommandConfirmation?

  /// The bundle to use for localization and other resources.
  var bundle: Bundle { get }

  /// The keyboard shortcut for the command, if any.
  var shortcut: CommandShortcut? { get }
}

@MainActor
extension CommandWithUI {

  /// By default, the name is a localized String using the command ID as the key.
  public func name(centre: Centre) -> String {
    String(localized: String.LocalizationValue(id), bundle: bundle)
  }

  /// By default, no confirmation is required.
  public func confirmation(centre: Centre) -> CommandConfirmation? { nil }

  /// A stock confirmation, titled with the command's name, for commands that want a simple one.
  ///
  /// A command opts into confirmation by returning a value from `confirmation(centre:)`:
  ///
  /// ```swift
  /// func confirmation(centre: Centre) -> CommandConfirmation? {
  ///   defaultConfirmation(centre: centre)
  /// }
  /// ```
  public func defaultConfirmation(centre: Centre) -> CommandConfirmation {
    CommandConfirmation(
      title: name(centre: centre),
      cancel: String(localized: .confirmationDefaultCancel),
      message: String(localized: .confirmationDefaultMessage),
      confirm: String(localized: .confirmationDefaultConfirm)
    )
  }

  /// By default, the help string is the localized entry for `"<id>.help"` in the command's
  /// bundle, or nil when the bundle has no such entry, so a control never shows the raw key.
  ///
  /// An entry that exists but is not translated into the user's language falls back to the
  /// development language, as other lookups do.
  public func help(centre: Centre) -> String? {
    let key = id + ".help"
    let missing = "\u{1}\(key)"
    let help = bundle.localizedString(forKey: key, value: missing, table: nil)
    return help == missing ? nil : help
  }

  /// By default, use the main bundle for localization and resources.
  public var bundle: Bundle { .main }

  /// By default, no shortcut is provided.
  public var shortcut: CommandShortcut? { nil }
}

@MainActor
extension CommandWithUndo where Self: CommandWithUI {
  /// UI commands name their undo action with their localized display name.
  public func undoActionName(centre: Centre) -> String { name(centre: centre) }
}
