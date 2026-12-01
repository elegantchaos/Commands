// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 17/03/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import SwiftUI
import UniformTypeIdentifiers

/// Resolution state for an importer-backed command before and after the picker runs.
public enum ImporterState {
  /// No importer result has been received yet.
  case unknown

  /// The importer completed successfully with the selected URLs.
  case chosen([URL])

  /// The importer failed with the captured error.
  case error(Error)
}

/// A UI-capable command that is driven by SwiftUI's file importer.
public protocol ImporterCommand: CommandWithUI {
  /// Supported content types for the importer presentation.
  var types: [UTType] { get }

  /// Whether the importer allows selecting multiple URLs.
  var allowsMultipleSelection: Bool { get }

  /// Mutable importer result state carried between picker presentation and execution.
  var state: ImporterState { get set }
}

/// Button that shows a file importer, then performs its command with the user's choice.
///
/// Pressing the button captures the command it was given at that moment, so a parent that
/// changes the command while the importer is open does not change what the choice is given to.
@available(watchOS, unavailable)
@available(tvOS, unavailable)
struct ImporterCommandButton<C: ImporterCommand, Centre: CommandCentre>: View
where C.Centre == Centre {
  /// The command the button performs.
  let command: C

  /// Command centre that resolves metadata and performs the command.
  let centre: Centre

  /// Optional semantic role applied to the visible button.
  let role: ButtonRole?

  /// The command whose importer is showing, or nil when it is not.
  @State private var request: C?

  /// The button, with the importer attached.
  var body: some View {
    let availability = centre.availability(command)
    Button(role: role, action: { request = command }) {
      CommandLabel(command: command, centre: centre)
    }
    .modifier(ImporterCommandModifier(request: $request, centre: centre))
    .commandPresentation(
      availability: availability,
      help: command.help(centre: centre),
      shortcut: command.shortcut
    )
  }
}
