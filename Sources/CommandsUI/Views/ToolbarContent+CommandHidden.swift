// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 16/10/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import SwiftUI

extension ToolbarContent {
  /// Hides the content while `isHidden` is true, so a hidden command leaves no slot.
  ///
  /// Toolbar content can be hidden on macOS, on iOS and visionOS 26.4 and later, and on tvOS and
  /// watchOS 27.2 and later. Earlier systems show the content unchanged, so there a hidden command
  /// leaves an empty item.
  @ToolbarContentBuilder
  func commandHidden(_ isHidden: Bool) -> some ToolbarContent {
    if #available(iOS 26.4, tvOS 27.2, watchOS 27.2, visionOS 26.4, *) {
      hidden(isHidden)
    } else {
      self
    }
  }
}
