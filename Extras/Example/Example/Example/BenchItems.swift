// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 27/11/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import Observation

/// The items the Confirmation, Import and Dynamic pages' commands change.
@Observable
final class BenchItems {
  /// How many items the Confirmation page has; clearing them asks first.
  var count = 3

  /// The names of the files most recently imported on the Import page.
  var importedFiles: [String] = []

  /// The trigger of the Dynamic page's most recent command, or "none".
  var lastTrigger = "none"

  /// How many times the Dynamic page's commands have run.
  var triggerCount = 0

  /// Whether the Dynamic page's secondary command, which confirms, can run.
  var isSecondaryEnabled = true
}

/// Supplies the items the Confirmation, Import and Dynamic pages' commands change.
protocol BenchItemsProvider: CommandCentre {
  /// The items the commands change.
  var items: BenchItems { get }
}
