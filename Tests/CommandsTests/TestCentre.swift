// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 21/01/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import Foundation
import Testing

/// Concrete command centre used to observe lifecycle hooks in tests.
@MainActor
private final class TestCentre: CommandCentre {
  /// Whether the simple command was executed.
  var testRan = false

  /// Whether the protocol-backed command was executed.
  var didTheThing = false

  /// Ordered list of command IDs passed to `recordStartedCommand`.
  var startedCommandIDs: [String] = []

  /// Ordered list of command IDs passed to `recordFinishedCommand`.
  var finishedCommandIDs: [String] = []

  /// Ordered outcomes passed to `recordFinishedCommand`.
  var finishedCommandOutcomes: [CommandOutcome] = []

  /// Command IDs that should currently report as running.
  var runningCommandIDs: Set<String> = []

  /// Errors reported after fire-and-forget command execution fails.
  var reportedCommandErrors: [any Error] = []

  /// Records when a command starts.
  func recordStartedCommand<C: Command>(_ command: C)
  where C.Centre == TestCentre {
    startedCommandIDs.append(command.id)
  }

  /// Records when a command finishes.
  func recordFinishedCommand<C: Command>(
    _ command: C,
    outcome: CommandOutcome
  ) where C.Centre == TestCentre {
    finishedCommandIDs.append(command.id)
    finishedCommandOutcomes.append(outcome)
  }

  /// Returns whether a command should report as running.
  func isRunning<C: Command>(_ command: C) -> Bool where C.Centre == TestCentre {
    runningCommandIDs.contains(command.id)
  }

  /// Captures a command execution error for assertions.
  func recordFailedCommand<C: Command>(_ command: C, error: any Error)
  where C.Centre == TestCentre {
    reportedCommandErrors.append(error)
  }
}

/// Simple command with configurable availability and result handling.
@MainActor
private struct TestCommand: Command {
  /// Stable identifier used by assertions.
  let id: String

  /// Availability to report to the command centre.
  let reportedAvailability: CommandAvailability

  /// Value returned when the command succeeds.
  let result: String

  /// Creates a test command with predictable behaviour.
  init(
    id: String = "test.command",
    reportingAvailabilityAs reportedAvailability: CommandAvailability = .enabled,
    result: String = "performed"
  ) {
    self.id = id
    self.reportedAvailability = reportedAvailability
    self.result = result
  }

  /// Returns the configured availability.
  func availability(centre: TestCentre) -> CommandAvailability {
    reportedAvailability
  }

  /// Marks the centre as executed and returns the configured result.
  func perform(centre: TestCentre) async throws -> String {
    centre.testRan = true
    return result
  }
}

/// Command that relies on the protocol default availability implementation.
@MainActor
private struct DefaultAvailabilityCommand: Command {
  /// Stable identifier used by assertions.
  let id = "test.default-availability"

  /// Performs no work and returns a constant value.
  func perform(centre: TestCentre) async throws -> String {
    "default"
  }
}

/// Error used by failing command tests.
private enum TestFailure: Error, Equatable {
  case expected
}

/// Command that always throws after recording that it ran.
@MainActor
private struct FailingCommand: Command {
  /// Stable identifier used by assertions.
  let id = "test.failing"

  /// Marks the centre as executed, then throws.
  func perform(centre: TestCentre) async throws -> String {
    centre.testRan = true
    throw TestFailure.expected
  }
}

@MainActor
struct TestCentreTests {
  /// Verifies that a command returns its result and records lifecycle hooks.
  @Test func testSimpleCommand() async throws {
    let centre = TestCentre()
    let command = TestCommand()
    #expect(centre.availability(command) == .enabled)
    #expect(centre.testRan == false)
    #expect(centre.startedCommandIDs.isEmpty)
    #expect(centre.finishedCommandIDs.isEmpty)

    let result = try await centre.perform(command)

    #expect(result == "performed")
    #expect(centre.testRan)
    #expect(centre.startedCommandIDs == [command.id])
    #expect(centre.finishedCommandIDs == [command.id])
    #expect(centre.finishedCommandOutcomes.count == 1)
    if case .succeeded = try #require(centre.finishedCommandOutcomes.first) {
    } else {
      Issue.record("Expected a successful command outcome.")
    }
  }

  /// Verifies that unavailable commands throw before lifecycle hooks fire.
  @Test(arguments: [CommandAvailability.disabled, .hidden])
  func testUnavailableCommandsThrowBeforeLifecycleHooks(_ availability: CommandAvailability)
    async throws
  {
    let centre = TestCentre()
    let command = TestCommand(reportingAvailabilityAs: availability)

    #expect(centre.availability(command) == availability)

    await #expect(throws: CommandError.commandUnavailable) {
      try await centre.perform(command)
    }

    #expect(centre.testRan == false)
    #expect(centre.startedCommandIDs.isEmpty)
    #expect(centre.finishedCommandIDs.isEmpty)
  }

  /// Verifies that thrown command errors still trigger `recordFinishedCommand`.
  @Test func testFailingCommandRecordsFinish() async throws {
    let centre = TestCentre()
    let command = FailingCommand()

    await #expect(throws: TestFailure.expected) {
      try await centre.perform(command)
    }

    #expect(centre.testRan)
    #expect(centre.startedCommandIDs == [command.id])
    #expect(centre.finishedCommandIDs == [command.id])
    #expect(centre.finishedCommandOutcomes.count == 1)
    guard case .failed(let error) = try #require(centre.finishedCommandOutcomes.first) else {
      Issue.record("Expected a failed command outcome.")
      return
    }
    #expect((error as? TestFailure) == .expected)
  }

  /// Verifies that the default command availability is `.enabled`.
  @Test func testDefaultAvailabilityImplementation() async throws {
    let centre = TestCentre()
    let command = DefaultAvailabilityCommand()

    #expect(command.availability(centre: centre) == .enabled)
    #expect(centre.availability(command) == .enabled)
  }

  /// Verifies that non-hidden running commands are surfaced as `.running`.
  @Test(arguments: [CommandAvailability.enabled, .disabled, .running, .runningSilently])
  func testAvailabilityMapsRunningStates(_ baseAvailability: CommandAvailability) async throws {
    let centre = TestCentre()
    let command = TestCommand(
      id: "test.running.\(baseAvailability)", reportingAvailabilityAs: baseAvailability)
    centre.runningCommandIDs.insert(command.id)

    #expect(centre.availability(command) == .running)
  }

  /// Verifies that hidden running commands are surfaced as `.runningSilently`.
  @Test func testAvailabilityMapsHiddenRunningState() async throws {
    let centre = TestCentre()
    let command = TestCommand(id: "test.hidden-running", reportingAvailabilityAs: .hidden)
    centre.runningCommandIDs.insert(command.id)

    #expect(centre.availability(command) == .runningSilently)
  }

  /// Verifies that a command the centre reports as running cannot be started again.
  @Test func testRunningCommandIsNotPerformedAgain() async throws {
    let centre = TestCentre()
    let command = TestCommand(id: "test.already-running")
    centre.runningCommandIDs.insert(command.id)

    await #expect(throws: CommandError.commandUnavailable) {
      try await centre.perform(command)
    }
    #expect(centre.testRan == false)
  }

  /// Verifies that fire-and-forget execution still runs the command and lifecycle hooks.
  @Test func testPerformWithoutWaitingRunsCommand() async throws {
    let centre = TestCentre()
    let command = TestCommand(id: "test.background")

    let task = centre.performWithoutWaiting(command)
    await task.value

    #expect(centre.testRan)
    #expect(centre.startedCommandIDs == [command.id])
    #expect(centre.finishedCommandIDs == [command.id])
  }

  /// Verifies that fire-and-forget command failures are reported to the command centre.
  @Test func testPerformWithoutWaitingReportsFailure() async {
    let centre = TestCentre()
    let command = FailingCommand()

    await centre.performWithoutWaiting(command).value

    #expect(centre.testRan)
    #expect(centre.finishedCommandIDs == [command.id])
    #expect(centre.reportedCommandErrors.count == 1)
    #expect(centre.reportedCommandErrors.first as? TestFailure == .expected)
  }

  /// Verifies that a protocol-constrained command can execute against a conforming centre.
  @Test func testProtocolCommand() async throws {
    let centre = TestCentre()

    #expect(centre.didTheThing == false)
    try await centre.perform(ProtocolCommand())
    #expect(centre.didTheThing)
  }
}

/// Conforms the test centre to the support protocol used by `ProtocolCommand`.
extension TestCentre: TestProtocol {
  /// Records that the protocol-backed command performed its work.
  func doTheThing() {
    didTheThing = true
  }
}
