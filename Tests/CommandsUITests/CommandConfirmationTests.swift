// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 21/04/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Testing

@testable import CommandsUI

/// Tests for the confirmation model.
@MainActor
struct CommandConfirmationTests {
  /// Checks that the string-based confirmation initializer preserves values.
  @Test func confirmationStoresExplicitStrings() async throws {
    let confirmation = CommandConfirmation(
      title: "Delete Item",
      cancel: "Cancel",
      message: "This action cannot be undone.",
      confirm: "Delete"
    )

    #expect(confirmation.title == "Delete Item")
    #expect(confirmation.cancel == "Cancel")
    #expect(confirmation.message == "This action cannot be undone.")
    #expect(confirmation.confirm == "Delete")
  }

  /// Checks that the localized-resource initializer resolves inline string literals.
  @Test func confirmationResolvesLocalizedResources() async throws {
    let confirmation = CommandConfirmation(
      titleKey: "Archive",
      cancelKey: "Not Now",
      messageKey: "Archive the current item?",
      confirmKey: "Archive It"
    )

    #expect(confirmation.title == "Archive")
    #expect(confirmation.cancel == "Not Now")
    #expect(confirmation.message == "Archive the current item?")
    #expect(confirmation.confirm == "Archive It")
  }
}
