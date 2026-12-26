// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import CommandsIntents
import Testing

/// Checks that intents ask for a command's confirmation before performing it.
///
/// Each test covers both ways to write an intent: with the default `perform()`, and with one that
/// returns the command's output.
@MainActor
struct CommandIntentConfirmationTests {
  /// The ways to write an intent.
  enum Form: CaseIterable {
    /// Uses the default `perform()`.
    case standard

    /// Returns what `performCommand()` gives it.
    case returningOutput

    /// Performs a confirming command as an intent of this form.
    @MainActor func perform(centre: CountingCentre, probe: ConfirmationProbe) async throws {
      switch self {
      case .standard: _ = try await ClearQuietlyIntent(centre: centre, probe: probe).perform()
      case .returningOutput: _ = try await ClearIntent(centre: centre, probe: probe).perform()
      }
    }
  }

  /// A centre with something to clear.
  private func filledCentre() -> CountingCentre {
    let centre = CountingCentre()
    centre.count = 3
    return centre
  }

  /// The user is asked once, about the command as it stands, and agreeing performs it once.
  @Test(arguments: Form.allCases)
  func agreeingPerformsTheCommandOnce(form: Form) async throws {
    let centre = filledCentre()
    let probe = ConfirmationProbe()
    try await form.perform(centre: centre, probe: probe)
    #expect(probe.titles == ["Clear 3?"])
    #expect(centre.clears == 1)
  }

  /// Declining stops the command, and the intent reports why it stopped.
  @Test(arguments: Form.allCases)
  func decliningStopsTheCommand(form: Form) async {
    let centre = filledCentre()
    let probe = ConfirmationProbe { throw CancellationError() }
    await #expect(throws: CancellationError.self) {
      try await form.perform(centre: centre, probe: probe)
    }
    #expect(centre.count == 3)
    #expect(centre.clears == 0)
  }

  /// A command that became unavailable while the user was deciding is refused.
  @Test(arguments: Form.allCases)
  func availabilityIsCheckedAgainAfterAsking(form: Form) async {
    let centre = filledCentre()
    let probe = ConfirmationProbe { centre.count = 0 }
    await #expect(throws: CommandError.commandUnavailable) {
      try await form.perform(centre: centre, probe: probe)
    }
    #expect(probe.titles.count == 1)
    #expect(centre.clears == 0)
  }

  /// The user is not asked about a command that cannot be performed.
  @Test(arguments: Form.allCases)
  func anUnavailableCommandIsRefusedWithoutAsking(form: Form) async {
    let probe = ConfirmationProbe()
    await #expect(throws: CommandError.commandUnavailable) {
      try await form.perform(centre: CountingCentre(), probe: probe)
    }
    #expect(probe.titles.isEmpty)
  }
}
