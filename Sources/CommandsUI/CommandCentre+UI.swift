// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 17/10/2025.
//  Copyright © 2025 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import SwiftUI
import UniformTypeIdentifiers

/// SwiftUI helpers for rendering and invoking commands from a `CommandCentre`.
@MainActor
extension CommandCentre {
  /// Returns a labelled button for the given command, or nothing when it is hidden.
  ///
  /// A command opts into confirmation by returning one from `confirmation(centre:)`. The button
  /// then confirms before performing it, in the mode the environment sets (`.local` unless a
  /// parent sets another with `commandConfirmation(_:)`). Pass `confirmation` to choose a mode for
  /// this button alone, including `.never` to skip confirmation.
  @ViewBuilder public func button<C: CommandWithUI>(
    _ command: C, role: ButtonRole? = nil, confirmation: CommandConfirmationMode? = nil
  ) -> some View where C.Centre == Self {
    CommandButton(command: command, centre: self, role: role, confirmation: confirmation)
  }

  /// Returns a button for the given command with custom content, or nothing when it is hidden.
  @ViewBuilder public func button<C: CommandWithUI, Content: View>(
    _ command: C, role: ButtonRole? = nil, confirmation: CommandConfirmationMode? = nil,
    content: () -> Content
  ) -> some View where C.Centre == Self {
    CommandButton(command: command, centre: self, role: role, confirmation: confirmation) { _ in
      content()
    }
  }

  /// Returns a button that passes the command into the content builder, or nothing when it is hidden.
  @ViewBuilder public func button<C: CommandWithUI, Content: View>(
    _ command: C, role: ButtonRole? = nil, confirmation: CommandConfirmationMode? = nil,
    content: (C) -> Content
  ) -> some View where C.Centre == Self {
    CommandButton(
      command: command, centre: self, role: role, confirmation: confirmation,
      content: content)
  }

  /// Return a button that resolves a concrete command from an activation trigger.
  ///
  /// The resolved command confirms first if it declares a confirmation, as `button(_:)` does.
  @ViewBuilder public func dynamicButton<C: CommandWithUI, Content: View>(
    role: ButtonRole? = nil,
    confirmation: CommandConfirmationMode? = nil,
    command: @escaping @MainActor (CommandTrigger) -> C,
    @ViewBuilder content: () -> Content
  ) -> some View where C.Centre == Self {
    DynamicCommandButton(
      centre: self,
      role: role,
      command: command,
      content: content(),
      confirmation: confirmation
    )
  }

  /// Return a labelled button that resolves a concrete command from an activation trigger.
  @ViewBuilder public func dynamicButton<C: CommandWithUI>(
    role: ButtonRole? = nil,
    confirmation: CommandConfirmationMode? = nil,
    command: @escaping @MainActor (CommandTrigger) -> C
  ) -> some View where C.Centre == Self {
    let primaryCommand = command(.primary)
    dynamicButton(role: role, confirmation: confirmation, command: command) {
      CommandLabel(command: primaryCommand, centre: self)
    }
  }

  /// Returns a toolbar item holding the button for the given command.
  ///
  /// Use this, not a `ToolbarItem` around `button(_:)`, to place a command in a toolbar: the
  /// item keeps the toolbar steady as the command's availability changes, and the caller's
  /// toolbar never reads that availability, as `CommandToolbarItem` describes.
  public func toolbarItem<C: CommandWithUI>(
    _ command: C, placement: ToolbarItemPlacement = .automatic,
    confirmation: CommandConfirmationMode? = nil
  ) -> CommandToolbarItem<C, Self, EmptyView> where C.Centre == Self {
    CommandToolbarItem(
      command: command, centre: self, placement: placement, confirmation: confirmation)
  }

  /// Returns a toolbar item holding a button for the given command with custom content, as
  /// `toolbarItem(_:placement:confirmation:)` describes.
  public func toolbarItem<C: CommandWithUI, Content: View>(
    _ command: C, placement: ToolbarItemPlacement = .automatic,
    confirmation: CommandConfirmationMode? = nil, @ViewBuilder content: () -> Content
  ) -> CommandToolbarItem<C, Self, Content> where C.Centre == Self {
    CommandToolbarItem(
      command: command, centre: self, placement: placement, confirmation: confirmation
    ) { _ in content() }
  }

  /// Returns a toolbar item group holding the button for the given command, steady as the
  /// command's availability changes, as `CommandToolbarItem` describes.
  public func toolbarItemGroup<C: CommandWithUI>(
    _ command: C, placement: ToolbarItemPlacement = .automatic,
    confirmation: CommandConfirmationMode? = nil
  ) -> CommandToolbarItemGroup<C, Self, EmptyView> where C.Centre == Self {
    CommandToolbarItemGroup(
      command: command, centre: self, placement: placement, confirmation: confirmation)
  }

  /// Returns a toolbar item group holding a button for the given command with custom content, as
  /// `toolbarItemGroup(_:placement:confirmation:)` describes.
  public func toolbarItemGroup<C: CommandWithUI, Content: View>(
    _ command: C, placement: ToolbarItemPlacement = .automatic,
    confirmation: CommandConfirmationMode? = nil, @ViewBuilder content: () -> Content
  ) -> CommandToolbarItemGroup<C, Self, Content> where C.Centre == Self {
    CommandToolbarItemGroup(
      command: command, centre: self, placement: placement, confirmation: confirmation
    ) { _ in content() }
  }

  /// Returns a labelled button for the given command, or nothing when it is hidden.
  /// When the button is pressed, an importer sheet is shown.
  /// When the import is confirmed, the command is performed with the selected URLs.
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  @ViewBuilder public func importer<C: CommandWithUI>(_ command: C, role: ButtonRole? = nil)
    -> some View where C: ImporterCommand, C.Centre == Self
  {
    ImporterCommandButton(command: command, centre: self, role: role)
  }

  /// Returns a button, for a context menu, that puts `command` in `request` when pressed.
  ///
  /// Attach an `ImporterCommandModifier` with the same binding to the view that owns the menu;
  /// it shows the importer and performs the command.
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  @ViewBuilder public func importerButton<C: ImporterCommand>(
    _ command: C,
    request: Binding<C?>
  ) -> some View where C.Centre == Self {
    ImporterCommandShowButton(command: command, centre: self, request: request)
  }
}

@MainActor
extension CommandCentreWithHistory {
  /// Returns a button that performs the next undo operation.
  @ViewBuilder public func historyUndoButton(
    role: ButtonRole? = nil,
    showsCommandPresentation: Bool = false
  ) -> some View {
    HistoryUndoButton(
      historyService: historyService,
      role: role,
      showsCommandPresentation: showsCommandPresentation
    )
  }

  /// Returns a button that performs the next redo operation.
  @ViewBuilder public func historyRedoButton(
    role: ButtonRole? = nil,
    showsCommandPresentation: Bool = false
  ) -> some View {
    HistoryRedoButton(
      historyService: historyService,
      role: role,
      showsCommandPresentation: showsCommandPresentation
    )
  }
}
