// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import AppIntents
import Commands
import CommandsIntents
import Foundation
import Testing

/// Checks that intents perform commands through their centre.
@MainActor
struct CommandIntentTests {
  /// An intent for a command without output performs it.
  @Test func performsTheCommand() async throws {
    let centre = CountingCentre()
    _ = try await CountIntent(centre: centre, isEnabled: true).perform()
    #expect(centre.count == 1)
  }

  /// The command's output is available to the intent.
  @Test func returnsTheOutput() async throws {
    let intent = CountAndReturnIntent(centre: CountingCentre())
    #expect(try await intent.perform().value == 1)
  }

  /// An unavailable command is refused, as it is everywhere else.
  @Test func refusesAnUnavailableCommand() async {
    let centre = CountingCentre()
    await #expect(throws: CommandError.commandUnavailable) {
      try await CountIntent(centre: centre, isEnabled: false).perform()
    }
    #expect(centre.count == 0)
  }

  /// The refusal is explained in words, here in English.
  @Test func refusalIsLocalized() {
    var resource = CommandError.commandUnavailable.localizedStringResource
    resource.locale = Locale(identifier: "en")
    #expect(String(localized: resource) == "This isn’t available at the moment.")
  }
}
