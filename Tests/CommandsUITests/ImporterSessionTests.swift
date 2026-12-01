// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 01/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import Foundation
import Icons
import Testing
import UniformTypeIdentifiers

@testable import CommandsUI

/// Importer command that records which target it was built for.
@MainActor
private struct TargetedImportCommand: ImporterCommand {
  /// The target the command imports into.
  let target: String

  /// The importer's result.
  var state: ImporterState = .unknown

  /// Identifier shared by every target, as a command type's identifier usually is.
  let id = "test.import"

  /// Any file can be imported.
  var types: [UTType] { [.item] }

  /// Only one file can be chosen.
  var allowsMultipleSelection: Bool { false }

  /// A fixed icon.
  func icon(centre: UITestCentre) -> Icon { Icon("square.and.arrow.down") }

  /// Performs no work.
  func perform(centre: UITestCentre) async throws {}
}

/// Tests that an importer performs the command it was opened for.
@MainActor
struct ImporterSessionTests {
  /// A file chosen in the importer goes to the command it was opened with, even when the
  /// control's command changes while the importer is open.
  @Test func completionUsesTheCommandTheImporterOpenedWith() throws {
    var session = ImporterSession<TargetedImportCommand>()
    session.open(TargetedImportCommand(target: "first"))
    let url = URL(filePath: "/tmp/chosen.txt")

    let result = session.complete(with: .success([url]))
    let completed = try #require(result)

    #expect(completed.target == "first")
    guard case .chosen(let urls) = completed.state else {
      Issue.record("Expected chosen URLs, got \(completed.state)")
      return
    }
    #expect(urls == [url])
  }

  /// The importer reports the picker's error to the command it was opened with.
  @Test func completionCarriesThePickersError() throws {
    var session = ImporterSession<TargetedImportCommand>()
    session.open(TargetedImportCommand(target: "first"))

    let result = session.complete(with: .failure(CocoaError(.fileReadNoPermission)))
    let completed = try #require(result)

    guard case .error = completed.state else {
      Issue.record("Expected an error, got \(completed.state)")
      return
    }
  }

  /// Each opening completes once, and reopening uses the command it was reopened with.
  @Test func eachOpeningCompletesOnceWithItsOwnCommand() throws {
    var session = ImporterSession<TargetedImportCommand>()
    #expect(session.complete(with: .success([])) == nil)

    session.open(TargetedImportCommand(target: "first"))
    _ = session.complete(with: .success([]))
    #expect(session.complete(with: .success([])) == nil)

    session.open(TargetedImportCommand(target: "second"))
    #expect(session.complete(with: .success([]))?.target == "second")
  }

  /// Cancelling the importer forgets the command, so nothing is performed.
  @Test func cancellingForgetsTheCommand() {
    var session = ImporterSession<TargetedImportCommand>()
    session.open(TargetedImportCommand(target: "first"))

    session.cancel()

    #expect(session.complete(with: .success([])) == nil)
  }
}
