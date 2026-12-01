// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 21/04/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import Icons
import Testing

@testable import CommandsUI

/// Minimal UI command used to exercise default `CommandWithUI` behavior.
@MainActor
private struct DefaultUICommand: CommandWithUI {
  /// Stable identifier used for localization lookups.
  let id = "confirmation.default.cancel"

  /// Returns a fixed icon for metadata assertions.
  func icon(centre: UITestCentre) -> Icon {
    Icon("square.and.pencil")
  }

  /// Performs no work.
  func perform(centre: UITestCentre) async throws {
  }
}

/// Tests for the defaults `CommandWithUI` provides.
@MainActor
struct CommandWithUITests {
  /// Verifies that the `CommandWithUI` defaults remain stable for commands that only supply an icon.
  @Test func commandWithUIDefaultsRemainStable() {
    let centre = UITestCentre()
    let command = DefaultUICommand()

    #expect(command.name(centre: centre) == "confirmation.default.cancel")
    #expect(command.help(centre: centre) == "confirmation.default.cancel.help")
    #expect(command.confirmation(centre: centre) == nil)
    #expect(command.shortcut == nil)
    #expect(command.bundle == .main)
    #expect(command.icon(centre: centre).systemImage == "square.and.pencil")
  }
}
