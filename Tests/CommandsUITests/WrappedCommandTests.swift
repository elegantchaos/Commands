// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 21/04/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import Foundation
import Icons
import Testing

@testable import CommandsUI

/// UI command with non-default metadata used to verify `WrappedCommand` forwarding.
@MainActor
private struct MetadataCommand: CommandWithUI {
  /// Stable identifier used by assertions.
  let id = "test.ui.metadata"

  /// Availability reported to the command centre.
  let reportedAvailability: CommandAvailability

  /// Result returned from command execution.
  let result: String

  /// Returns the configured availability.
  func availability(centre: UITestCentre) -> CommandAvailability {
    reportedAvailability
  }

  /// Returns a fixed icon for metadata assertions.
  func icon(centre: UITestCentre) -> Icon {
    Icon("network")
  }

  /// Returns a centre-aware display name.
  func name(centre: UITestCentre) -> String {
    "Metadata Command"
  }

  /// Returns a centre-aware help string.
  func help(centre: UITestCentre) -> String? {
    "Helpful metadata"
  }

  /// Returns an explicit confirmation model.
  func confirmation(centre: UITestCentre) -> CommandConfirmation? {
    .init(
      title: "Confirm Metadata",
      cancel: "Cancel",
      message: "Proceed with metadata command?",
      confirm: "Proceed"
    )
  }

  /// Returns no shortcut so forwarding stays explicit.
  var shortcut: CommandShortcut? { nil }

  /// Uses Foundation's bundle to make forwarding assertions deterministic.
  var bundle: Bundle { Bundle(for: MetadataBundleToken.self) }

  /// Returns the configured result.
  func perform(centre: UITestCentre) async throws -> String {
    centre.performedCommandIDs.append(id)
    return result
  }
}

/// Wrapped command variant that overrides one metadata hook while inheriting the rest.
@MainActor
private final class OverridingWrappedCommand: WrappedCommand<MetadataCommand> {
  /// Returns a replacement display name to prove override behavior.
  override func name(centre: UITestCentre) -> String {
    "Wrapped Metadata Command"
  }
}

/// Bundle token used to provide a deterministic non-main bundle for forwarding tests.
private final class MetadataBundleToken {
}

/// Tests for `WrappedCommand` forwarding and overrides.
@MainActor
struct WrappedCommandTests {
  /// Verifies that `WrappedCommand` forwards all metadata, availability, and execution by default.
  @Test func wrappedCommandForwardsWrappedBehavior() async throws {
    let centre = UITestCentre()
    let wrapped = WrappedCommand(
      MetadataCommand(reportedAvailability: .disabled, result: "forwarded"))

    #expect(wrapped.id == "test.ui.metadata")
    #expect(wrapped.icon(centre: centre).systemImage == "network")
    #expect(wrapped.name(centre: centre) == "Metadata Command")
    #expect(wrapped.help(centre: centre) == "Helpful metadata")
    #expect(wrapped.confirmation(centre: centre)?.title == "Confirm Metadata")
    #expect(wrapped.bundle == Bundle(for: MetadataBundleToken.self))
    #expect(wrapped.shortcut == nil)
    #expect(wrapped.availability(centre: centre) == .disabled)

    let result = try await wrapped.perform(centre: centre)
    #expect(result == "forwarded")
  }

  /// Verifies that `WrappedCommand` subclasses can override selected metadata while inheriting the rest.
  @Test func wrappedCommandAllowsSelectiveOverrides() {
    let centre = UITestCentre()
    let wrapped = OverridingWrappedCommand(
      MetadataCommand(reportedAvailability: .enabled, result: "ignored"))

    #expect(wrapped.name(centre: centre) == "Wrapped Metadata Command")
    #expect(wrapped.help(centre: centre) == "Helpful metadata")
    #expect(wrapped.icon(centre: centre).systemImage == "network")
    #expect(wrapped.confirmation(centre: centre)?.confirm == "Proceed")
  }
}
