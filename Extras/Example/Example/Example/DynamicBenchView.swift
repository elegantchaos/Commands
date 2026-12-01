// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 01/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import CommandsUI
import SwiftUI

/// Shows a dynamic button, which chooses its command from the gesture: a tap or click performs
/// the primary variant, and a long press, or a Command-click on macOS, the secondary one.
struct DynamicBenchView: View {
  /// The command centre.
  let centre: ExampleCentre

  /// The dynamic button, the trigger it last ran, and a switch that disables the secondary
  /// variant.
  var body: some View {
    @Bindable var items = centre.items
    Form {
      centre.dynamicButton { RecordTriggerCommand(trigger: $0) }
      LabeledContent("Last trigger", value: items.lastTrigger)
        .accessibilityIdentifier("bench.dynamic.last")
      LabeledContent("Runs", value: "\(items.triggerCount)")
        .accessibilityIdentifier("bench.dynamic.count")
      Toggle("Secondary enabled", isOn: $items.isSecondaryEnabled)
    }
    .navigationTitle("Dynamic")
  }
}

#Preview {
  DynamicBenchView(centre: ExampleCentre())
}
