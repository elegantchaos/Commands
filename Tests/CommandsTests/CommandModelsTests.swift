// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 13/03/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import Foundation
import Testing

/// Verifies the lightweight value types exposed by the Commands module.
struct CommandModelsTests {
  /// Checks that trigger ordering and raw values remain stable.
  @Test func commandTriggerOrderingAndRawValuesRemainStable() async throws {
    #expect(CommandTrigger.allCases == [.primary, .secondary, .tertiary])
    #expect(CommandTrigger.primary.rawValue == "primary")
    #expect(CommandTrigger.secondary.rawValue == "secondary")
    #expect(CommandTrigger.tertiary.rawValue == "tertiary")
  }

  /// Verifies that a command running silently is hidden, as a hidden command is.
  @Test func hiddenAndSilentlyRunningCommandsAreHidden() {
    #expect(CommandAvailability.hidden.isHidden)
    #expect(CommandAvailability.runningSilently.isHidden)
    #expect(CommandAvailability.enabled.isHidden == false)
    #expect(CommandAvailability.disabled.isHidden == false)
    #expect(CommandAvailability.running.isHidden == false)
  }
}
