// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import AppIntents
import Commands
import CommandsIntents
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

  /// The refusal is explained in the user's language.
  @Test func refusalIsLocalized() {
    let message = String(localized: CommandError.commandUnavailable.localizedStringResource)
    #expect(message == "This isn’t available at the moment.")
  }
}

/// A centre that counts the commands it performs.
@MainActor
private final class CountingCentre: CommandCentre {
  /// How many commands have been performed.
  var count = 0

  /// Creates a centre that has performed nothing.
  nonisolated init() {}
}

/// Adds one to the centre's count.
private struct CountCommand: Command {
  /// The command's identity.
  let id = "count"

  /// Whether the command can be performed.
  let isEnabled: Bool

  /// Disabled when the test asks for that.
  func availability(centre: CountingCentre) -> CommandAvailability {
    isEnabled ? .enabled : .disabled
  }

  /// Counts.
  func perform(centre: CountingCentre) async throws {
    centre.count += 1
  }
}

/// Adds one to the centre's count and returns it.
private struct CountAndReturnCommand: Command {
  /// The command's identity.
  let id = "count.return"

  /// Counts and returns the count.
  func perform(centre: CountingCentre) async throws -> Int {
    centre.count += 1
    return centre.count
  }
}

/// Performs `CountCommand` with the default implementation.
private struct CountIntent: CommandIntent {
  /// The title shown in Shortcuts.
  static let title: LocalizedStringResource = "Count"

  /// The centre under test.
  var centre = CountingCentre()

  /// Whether the command can be performed.
  var isEnabled = true

  /// The command to perform.
  func command() -> CountCommand { CountCommand(isEnabled: isEnabled) }

  /// The centre under test.
  func commandCentre() -> CountingCentre { centre }
}

/// Performs `CountAndReturnCommand` and passes its output on.
private struct CountAndReturnIntent: CommandIntent {
  /// The title shown in Shortcuts.
  static let title: LocalizedStringResource = "Count And Return"

  /// The centre under test.
  var centre = CountingCentre()

  /// The command to perform.
  func command() -> CountAndReturnCommand { CountAndReturnCommand() }

  /// The centre under test.
  func commandCentre() -> CountingCentre { centre }

  /// Returns the command's output as the intent's value.
  func perform() async throws -> some IntentResult & ReturnsValue<Int> {
    .result(value: try await performCommand())
  }
}
