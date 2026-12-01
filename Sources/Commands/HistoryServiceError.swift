// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 13/08/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Foundation

/// Errors reported while performing a history operation.
public enum HistoryServiceError: Error, Equatable, Sendable {
  /// An undo or redo operation is already in progress.
  case historyOperationInProgress

  /// A forward command must finish before a history operation can begin.
  case forwardCommandInProgress
}
