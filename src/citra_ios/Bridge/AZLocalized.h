// Copyright 2026 Citra Emulator Project / Azahar Emulator Project
// Licensed under GPLv3 or any later version
// Refer to the LICENSE.txt file included.

#pragma once

#import <Foundation/Foundation.h>

/// A message shown in the app, translated with the app's Localizable.strings (the English text is
/// the key).
#define AZLocalized(text) [NSBundle.mainBundle localizedStringForKey:(text) value:nil table:nil]
