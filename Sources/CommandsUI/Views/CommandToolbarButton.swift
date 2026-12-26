// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 16/10/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import SwiftUI

/// A command's button for toolbar content, held in a fixed stack.
///
/// On macOS, a toolbar item whose content's outermost view is conditional makes SwiftUI rebuild
/// every item in the window's toolbar each time that content re-evaluates, even when the
/// condition has not changed, so the whole toolbar flickers. A command button is conditional,
/// since it leaves itself out while its command is hidden, so `CommandToolbarItem` and
/// `CommandToolbarItemGroup` hold it inside this stack, which adds no spacing.
struct CommandToolbarButton<C: CommandWithUI, Centre: CommandCentre, Content: View>: View
where C.Centre == Centre {
  /// The command the button performs.
  let command: C

  /// The centre that evaluates and performs the command.
  let centre: Centre

  /// Where the button presents the command's confirmation, or nil to use the environment's.
  let confirmation: CommandConfirmationMode?

  /// Custom label content, built once from the command, or nil for the command's standard label.
  let content: Content?

  /// Whether the command is hidden, for the toolbar content holding the button.
  var isHidden: Bool { centre.availability(command).isHidden }

  /// The button inside a stack that adds no spacing.
  ///
  /// AppKit measures a toolbar item even while it is hidden, and warns when its view has no size.
  /// The stack is empty while the command is hidden, so it takes a minimum size then.
  var body: some View {
    let minimumSize: CGFloat? = isHidden ? 1 : nil
    VStack(spacing: 0) {
      CommandButton(
        command: command, centre: centre, confirmation: confirmation, optionalContent: content)
    }
    .frame(minWidth: minimumSize, minHeight: minimumSize)
  }
}
