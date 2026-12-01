// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 01/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

#if DEBUG
  import Commands
  import Icons
  import SwiftUI

  /// Command centre for previews, with a history so the History buttons have something to show.
  @MainActor
  @Observable
  private final class PreviewCentre: CommandCentreWithHistory {
    /// History shown by the History buttons.
    let historyService = HistoryService()
  }

  /// Command for previews, with a fixed availability and an optional confirmation.
  @MainActor
  private struct PreviewCommand: CommandWithUI, CommandWithHistory {
    /// Centre type, declared because inference cannot resolve a command that is its own reversal.
    typealias Centre = PreviewCentre

    /// Output type, declared for the same reason as `Centre`.
    typealias Output = Void

    /// The command's name, which also identifies it.
    let title: String

    /// The availability the command reports.
    var reportedAvailability = CommandAvailability.enabled

    /// Whether the command asks for confirmation.
    var confirms = false

    /// Identifier derived from the name.
    var id: String { "preview.\(title)" }

    /// The name shown on the command's controls.
    func name(centre: PreviewCentre) -> String { title }

    /// A fixed icon.
    func icon(centre: PreviewCentre) -> Icon { Icon("star") }

    /// Help naming the command.
    func help(centre: PreviewCentre) -> String? { "Preview \(title)" }

    /// The configured availability.
    func availability(centre: PreviewCentre) -> CommandAvailability { reportedAvailability }

    /// The stock confirmation, when the command confirms.
    func confirmation(centre: PreviewCentre) -> CommandConfirmation? {
      confirms ? defaultConfirmation(centre: centre) : nil
    }

    /// Does nothing.
    func perform(centre: PreviewCentre) async throws {}

    /// Reverses itself, so the History buttons have a step to name.
    func reversal(centre: PreviewCentre) -> PreviewCommand? { self }
  }

  #Preview("Command buttons") {
    let centre = PreviewCentre()
    VStack(spacing: 12) {
      centre.button(PreviewCommand(title: "Enabled"))
      centre.button(PreviewCommand(title: "Disabled", reportedAvailability: .disabled))
      centre.button(PreviewCommand(title: "Running", reportedAvailability: .running))
      centre.button(PreviewCommand(title: "Confirming", confirms: true))
      centre.button(PreviewCommand(title: "Custom")) {
        Label("Custom Label", systemImage: "paintbrush")
      }
    }
    .padding()
  }

  #Preview("History buttons") {
    let centre = PreviewCentre()
    try? centre.historyService.recordUndo(
      PreviewCommand(title: "Rename"), of: PreviewCommand(title: "Rename"), centre: centre)
    return VStack(spacing: 12) {
      centre.historyUndoButton(showsCommandPresentation: true)
      centre.historyRedoButton(showsCommandPresentation: true)
      centre.historyUndoButton()
    }
    .padding()
  }
#endif
