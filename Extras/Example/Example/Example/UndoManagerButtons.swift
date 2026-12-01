// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 27/11/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import SwiftUI

/// Undo and redo buttons for an `UndoManager`, titled with the system's menu titles.
///
/// `UndoManager` is not observable, so the view copies the manager's state when the manager
/// reports a change. The buttons keep their identity, so focus and other control state survive.
struct UndoManagerButtons: View {
  /// The undo manager the buttons drive.
  let undoManager: UndoManager?

  /// The undo manager's state, as last reported.
  @State private var state = UndoState()

  /// Shows Undo and Redo buttons, disabled when there is nothing to undo or redo.
  var body: some View {
    HStack {
      Button(state.undoTitle, action: undo)
        .disabled(!state.canUndo)
      Button(state.redoTitle, action: redo)
        .disabled(!state.canRedo)
    }
    .onAppear(perform: refresh)
    .onChange(of: undoManager.map(ObjectIdentifier.init)) { refresh() }
    .onReceive(changes(.NSUndoManagerDidCloseUndoGroup)) { _ in refresh() }
    .onReceive(changes(.NSUndoManagerDidUndoChange)) { _ in refresh() }
    .onReceive(changes(.NSUndoManagerDidRedoChange)) { _ in refresh() }
  }

  /// Undoes the most recent group.
  private func undo() {
    undoManager?.undo()
  }

  /// Redoes the most recently undone group.
  private func redo() {
    undoManager?.redo()
  }

  /// Copies the undo manager's current state.
  private func refresh() {
    state = UndoState(undoManager)
  }

  /// Publishes the undo manager's notifications with the supplied name.
  private func changes(_ name: Notification.Name) -> NotificationCenter.Publisher {
    NotificationCenter.default.publisher(for: name, object: undoManager)
  }
}

/// A copy of the parts of an `UndoManager`'s state that the undo and redo buttons show.
private struct UndoState {
  /// Whether there is anything to undo.
  var canUndo = false

  /// Whether there is anything to redo.
  var canRedo = false

  /// The Undo button's title, such as "Undo Increment".
  var undoTitle = "Undo"

  /// The Redo button's title, such as "Redo Increment".
  var redoTitle = "Redo"

  /// Creates an empty state.
  init() {}

  /// Copies the state of `undoManager`, or the empty state when there is none.
  init(_ undoManager: UndoManager?) {
    guard let undoManager else { return }
    canUndo = undoManager.canUndo
    canRedo = undoManager.canRedo
    undoTitle = undoManager.undoMenuItemTitle
    redoTitle = undoManager.redoMenuItemTitle
  }
}
