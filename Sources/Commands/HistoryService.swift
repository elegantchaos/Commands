// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 13/08/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Foundation
import Observation

/// A lightweight, observable history of reversible commands.
///
/// The cursor separates completed history from entries that can be redone.
/// Each successful history operation replaces the executed entry with the
/// entry for its reversal, so undo and redo can traverse the same
/// history in either direction. Each service owns all state for its active
/// history operation; it does not use global or task-local state.
@MainActor
@Observable
open class HistoryService {
  /// An active history operation and its execution context.
  ///
  /// Keeping these values in one enum makes it impossible to expose a history
  /// mode without its matching execution context.
  private enum ActiveOperation {
    /// Reverses a completed history entry using the associated context.
    case undo(CommandExecutionContext)

    /// Reapplies an undone history entry using the associated context.
    case redo(CommandExecutionContext)

    /// The execution context carried by the operation.
    var context: CommandExecutionContext {
      switch self {
      case .undo(let context), .redo(let context):
        context
      }
    }
  }

  /// Entries for completed and redoable history steps.
  var undoStack: [HistoryEntry] = []

  /// The number of completed entries at the front of `undoStack`.
  var undoCursor = 0

  /// Active history operation and its execution context.
  private var activeOperation: ActiveOperation?

  /// Number of forward commands that have started but not yet finished.
  ///
  /// Forward commands can overlap, so this is a count rather than another
  /// active-operation case. History operations are rejected until the count reaches zero.
  private var forwardCommandCount = 0

  /// Whether an undo or redo operation is currently being performed.
  ///
  /// This module-internal query lets `CommandCentreWithHistory` protect history
  /// without exposing additional public state.
  var isPerformingHistoryOperation: Bool {
    activeOperation != nil
  }

  /// Whether an undo operation is currently being performed.
  public var isUndoing: Bool {
    if case .undo = activeOperation {
      true
    } else {
      false
    }
  }

  /// Whether a redo operation is currently being performed.
  public var isRedoing: Bool {
    if case .redo = activeOperation {
      true
    } else {
      false
    }
  }

  /// Creates an empty history.
  public init() {
  }

  /// Whether there is an entry that can be undone.
  open var hasUndo: Bool {
    nextUndo != nil
  }

  /// The entry that will be performed by the next undo operation.
  open var nextUndo: HistoryEntry? {
    guard undoCursor > 0 else {
      return nil
    }
    return undoStack[undoCursor - 1]
  }

  /// Whether there is an entry that can be redone.
  open var hasRedo: Bool {
    nextRedo != nil
  }

  /// The entry that will be performed by the next redo operation.
  open var nextRedo: HistoryEntry? {
    guard undoCursor < undoStack.count else {
      return nil
    }
    return undoStack[undoCursor]
  }

  /// Whether an undo can be performed now: the pending entry's availability, unless the service
  /// would refuse the request.
  ///
  /// It is `.running` while an undo is in progress, and `.disabled` when there is nothing to undo,
  /// while a redo is in progress, or while forward commands are running, since `performUndo()`
  /// rejects requests made then. A hidden entry stays hidden.
  public var undoAvailability: CommandAvailability {
    availability(of: nextUndo, isPerforming: isUndoing)
  }

  /// Whether a redo can be performed now: the pending entry's availability, unless the service
  /// would refuse the request.
  ///
  /// It is `.running` while a redo is in progress, and `.disabled` when there is nothing to redo,
  /// while an undo is in progress, or while forward commands are running, since `performRedo()`
  /// rejects requests made then. A hidden entry stays hidden.
  public var redoAvailability: CommandAvailability {
    availability(of: nextRedo, isPerforming: isRedoing)
  }

  /// Combines an entry's availability with the service's state for one direction.
  private func availability(of entry: HistoryEntry?, isPerforming: Bool) -> CommandAvailability {
    guard let entry else { return .disabled }
    let entryAvailability = entry.availability()
    if entryAvailability.isHidden { return entryAvailability }
    if isPerforming { return .running }
    if isPerformingHistoryOperation || forwardCommandCount > 0 { return .disabled }
    return entryAvailability
  }

  /// Records the reversal of an action as the latest step, and discards any entries that could be redone.
  ///
  /// `action` names the step in undo and redo controls. It is passed in, not taken from `reversal`,
  /// because the step is named after what the user did, not the command that reverses it:
  /// undoing "Increment" performs a decrement, but the control should still say "Undo Increment"
  /// and then "Redo Increment". The entry keeps the action as it swaps between the reversal and
  /// the original command. `CommandCentreWithHistory` calls this with each successful command's
  /// reversal; call it directly only to add history that did not come from a forward command.
  ///
  /// Throws `HistoryServiceError.historyOperationInProgress` while an undo or redo is in progress,
  /// since that operation holds the position of the entry it will replace.
  open func recordUndo<C: CommandWithHistory, A: Command>(
    _ reversal: C, of action: A, centre: C.Centre
  ) throws where A.Centre == C.Centre {
    guard isPerformingHistoryOperation == false else {
      throw HistoryServiceError.historyOperationInProgress
    }

    undoStack.removeSubrange(undoCursor...)
    undoStack.append(HistoryEntry(command: reversal, action: action, centre: centre))
    undoCursor = undoStack.count
  }

  /// Marks the start of a forward command that can change undo history.
  ///
  /// Every call must be paired with `finishForwardCommand()` after the command
  /// completes, including when it throws.
  public func beginForwardCommand() {
    forwardCommandCount += 1
  }

  /// Marks the completion of a forward command that can change undo history.
  public func finishForwardCommand() {
    precondition(forwardCommandCount > 0, "No forward command is in progress.")
    forwardCommandCount -= 1
  }

  /// Performs the entry that reverses the latest completed step.
  ///
  /// The entry remains available when it throws. Calls made while undo or
  /// redo is in progress throw `HistoryServiceError.historyOperationInProgress`.
  /// Calls made while forward commands are active throw
  /// `HistoryServiceError.forwardCommandInProgress`.
  open func performUndo() async throws {
    guard isPerformingHistoryOperation == false else {
      throw HistoryServiceError.historyOperationInProgress
    }

    guard forwardCommandCount == 0 else {
      throw HistoryServiceError.forwardCommandInProgress
    }

    guard undoCursor > 0 else {
      return
    }

    let index = undoCursor - 1
    let entry = undoStack[index]
    let context = CommandExecutionContext()
    activeOperation = .undo(context)
    defer {
      activeOperation = nil
    }

    try Task.checkCancellation()
    let replacement = try await entry.perform(in: context)
    updateHistory(at: index, with: replacement, cursor: index)
  }

  /// Performs the entry that reapplies the latest undone step.
  ///
  /// The entry remains available when it throws. Calls made while undo or
  /// redo is in progress throw `HistoryServiceError.historyOperationInProgress`.
  /// Calls made while forward commands are active throw
  /// `HistoryServiceError.forwardCommandInProgress`.
  open func performRedo() async throws {
    guard isPerformingHistoryOperation == false else {
      throw HistoryServiceError.historyOperationInProgress
    }

    guard forwardCommandCount == 0 else {
      throw HistoryServiceError.forwardCommandInProgress
    }

    guard undoCursor < undoStack.count else {
      return
    }

    let index = undoCursor
    let entry = undoStack[index]
    let context = CommandExecutionContext()
    activeOperation = .redo(context)
    defer {
      activeOperation = nil
    }

    try Task.checkCancellation()
    let replacement = try await entry.perform(in: context)
    updateHistory(at: index, with: replacement, cursor: index + 1)
  }

  /// Replaces a performed entry with the entry for its reversal, or removes it when absent.
  private func updateHistory(
    at index: Int,
    with replacement: HistoryEntry?,
    cursor: Int
  ) {
    if let replacement {
      undoStack[index] = replacement
      undoCursor = cursor
    } else {
      undoStack.remove(at: index)
      undoCursor = index
    }
  }

  /// Returns whether the supplied context is active for this service.
  func isActive(_ context: CommandExecutionContext?) -> Bool {
    activeOperation?.context === context
  }

  /// Textual description of the stack.
  open var stackDescription: String {
    undoStack
      .map { $0.id }
      .joined(separator: " > ")
  }
}

@MainActor
extension HistoryService: @MainActor CustomDebugStringConvertible {
  public var debugDescription: String { stackDescription }
}
