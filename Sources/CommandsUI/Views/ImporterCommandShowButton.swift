// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 17/04/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import SwiftUI

/// Button that requests an importer for its command, for a context menu.
///
/// Pressing it puts the command in `request`; an `ImporterCommandModifier` with the same binding,
/// attached to the view that owns the menu, shows the importer and performs the command.
@available(watchOS, unavailable)
@available(tvOS, unavailable)
public struct ImporterCommandShowButton<C: ImporterCommand, Centre: CommandCentre>: View
where C.Centre == Centre {
  /// Command whose importer the button requests.
  let command: C

  /// Command centre used to resolve command metadata.
  let centre: Centre

  /// The importer request the button sets.
  @Binding var request: C?

  /// Creates a button that requests an importer for `command`.
  public init(command: C, centre: Centre, request: Binding<C?>) {
    self.command = command
    self.centre = centre
    self._request = request
  }

  /// Renders the button that requests the importer.
  public var body: some View {
    let availability = centre.availability(command)
    Button(action: { request = command }) {
      CommandLabel(command: command, centre: centre)
    }
    .commandPresentation(
      availability: availability,
      help: command.help(centre: centre),
      shortcut: nil
    )
  }
}
