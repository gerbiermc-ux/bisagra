// Copyright 2026 Citra Emulator Project / Azahar Emulator Project
// Licensed under GPLv3 or any later version
// Refer to the LICENSE.txt file included.

import SwiftUI

struct GameIconView: View {
    let icon: UIImage?
    var size: CGFloat = 55

    var body: some View {
        Group {
            if let icon {
                Image(uiImage: icon)
                    .resizable()
                    .interpolation(.medium)
                    .aspectRatio(contentMode: .fill)
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: size * 0.18)
                        .fill(Color.gray.opacity(0.2))
                    Image(systemName: "gamecontroller.fill")
                        .font(.system(size: size * 0.4))
                        .foregroundStyle(.gray)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.18))
    }
}

/// A row of the game list.
struct GameRowView: View {
    let game: Game
    @ObservedObject private var stats = GameStatsStore.shared

    var body: some View {
        HStack(spacing: 16) {
            GameIconView(icon: game.icon)
            VStack(alignment: .leading, spacing: 4) {
                Text(game.displayTitle)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                HStack(spacing: 6) {
                    CompatibilityBadge(game: game)
                    Text(game.publisher.isEmpty ? game.programIDString : game.publisher)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer()
            if stats.isFavorite(game) {
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
                    .accessibilityLabel("Favorite")
            }
            if game.isEncrypted {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.orange)
                    .accessibilityLabel("Encrypted")
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}
