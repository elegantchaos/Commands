// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 25/12/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Commands
import Foundation

/// What Shortcuts and Siri tell the user when a command refuses to run.
extension CommandError: CustomLocalizedStringResourceConvertible {
  /// A description of the error for the user.
  public var localizedStringResource: LocalizedStringResource {
    switch self {
    case .commandUnavailable: .errorCommandUnavailable
    }
  }
}
