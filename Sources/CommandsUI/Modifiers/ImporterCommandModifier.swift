// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 17/04/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import SwiftUI

/// Modifier that shows the file importer for an `ImporterCommand` while `request` holds one,
/// and performs that command with the user's choice.
///
/// `centre.importer(_:role:)` attaches one of these to its button, so most views never use it
/// directly. A file importer attached to a context menu does not work, so for a menu, attach
/// this modifier to the view that owns the menu, and put `centre.importerButton(_:request:)`
/// in the menu with the same binding. The button puts its command in the request, so the
/// importer performs the command whose item was chosen, and one modifier can serve the menus
/// of every row in a list.
@available(watchOS, unavailable)
@available(tvOS, unavailable)
public struct ImporterCommandModifier<C: ImporterCommand, Centre: CommandCentre>: ViewModifier
where C.Centre == Centre {
  /// The command whose importer should be shown, or nil when none should be.
  @Binding var request: C?

  /// Command centre used to execute the importer-backed command.
  let centre: Centre

  /// The command the open importer will perform.
  @State private var session = ImporterSession<C>()

  /// Confirms the chosen input before performing, when the command declares a confirmation.
  private let confirmationState = CommandConfirmationState()

  /// Creates a modifier that shows an importer for each command put in `request`.
  public init(request: Binding<C?>, centre: Centre) {
    self._request = request
    self.centre = centre
  }

  /// Applies the importer sheet and forwards its result into the requested command.
  ///
  /// The command is captured when the importer opens. Once the user has chosen, it asks for its
  /// confirmation, if it declares one, as a command button does, and runs only if the user
  /// accepts.
  public func body(content: Content) -> some View {
    content
      .fileImporter(
        isPresented: isPresented,
        allowedContentTypes: request?.types ?? [],
        allowsMultipleSelection: request?.allowsMultipleSelection ?? false,
        onCompletion: complete,
        onCancellation: { session.cancel() }
      )
      .onChange(of: request != nil, initial: true) {
        if let request { session.open(request) }
      }
      .commandLocalConfirmation(confirmationState)
  }

  /// Whether the importer is showing, cleared when the importer dismisses itself.
  private var isPresented: Binding<Bool> {
    Binding(
      get: { request != nil },
      set: { isPresented in
        if isPresented == false { request = nil }
      }
    )
  }

  /// Performs the captured command with the user's choice, after any confirmation.
  private func complete(_ result: Result<[URL], any Error>) {
    guard let chosen = session.complete(with: result) else { return }
    confirmationState.request(chosen.confirmation(centre: centre), mode: nil) { [centre] in
      centre.performWithoutWaiting(chosen)
    }
  }
}
