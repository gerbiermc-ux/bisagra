// Copyright 2026 Citra Emulator Project / Azahar Emulator Project
// Licensed under GPLv3 or any later version
// Refer to the LICENSE.txt file included.

import Foundation

/// The translation of a text that is only known while the app runs (a name from a table, the
/// label of an option). The English text is the key; a text without a translation stays as it is.
func tr(_ text: String) -> String {
    Bundle.main.localizedString(forKey: text, value: text, table: nil)
}
