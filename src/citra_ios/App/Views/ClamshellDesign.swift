// Copyright 2026 Citra Emulator Project / Azahar Emulator Project
// Licensed under GPLv3 or any later version
// Refer to the LICENSE.txt file included.

import SwiftUI
import UIKit

// The look of this version of the app: two panels joined by a hinge, as in the app icon.

/// The colors of the app icon.
enum ShellColor {
    static let ink = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.133, green: 0.216, blue: 0.255, alpha: 1)
            : UIColor(red: 0.086, green: 0.141, blue: 0.169, alpha: 1)
    })
    /// Behind the lists and the library: a flat, cool gray that belongs to the ink of the shell.
    static let background = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.051, green: 0.082, blue: 0.098, alpha: 1)
            : UIColor(red: 0.914, green: 0.937, blue: 0.933, alpha: 1)
    })
    static let darkInk = Color(hex: "16242B")
    static let sun = Color(hex: "F4B62C")
    static let cream = Color(hex: "FFF3D6")
    static let teal = Color(hex: "2A9D8F")
    static let coral = Color(hex: "E8694A")
}

/// The hinge between two panels. It overlaps both of them.
private struct Hinge: View {
    var height: CGFloat

    var body: some View {
        HStack {
            Capsule().fill(ShellColor.ink).frame(width: height * 2.4)
            Spacer()
            Capsule().fill(ShellColor.coral).frame(width: height * 4, height: height * 0.7)
            Spacer()
            Capsule().fill(ShellColor.ink).frame(width: height * 2.4)
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

/// Two panels joined by a hinge.
struct Clamshell<Top: View, Bottom: View>: View {
    var cornerRadius: CGFloat = 24
    var hingeHeight: CGFloat = 18
    @ViewBuilder var top: () -> Top
    @ViewBuilder var bottom: () -> Bottom

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        VStack(spacing: 0) {
            top().background(ShellColor.ink, in: shape)
            Hinge(height: hingeHeight)
                .padding(.horizontal, cornerRadius * 1.3)
                .padding(.vertical, -hingeHeight * 0.22)
            bottom().background(ShellColor.ink, in: shape)
        }
    }
}

/// The main action of a screen: dark text on the icon's yellow, readable in light and dark mode.
struct ShellButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(ShellColor.darkInk)
            .padding(.horizontal, 22)
            .padding(.vertical, 13)
            .background(ShellColor.sun, in: Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// The game played last, ready to go on with.
struct ContinueCard: View {
    let game: Game
    let entry: GameStatsStore.Entry
    let play: () -> Void

    var body: some View {
        Button(action: play) {
            Clamshell {
                HStack(spacing: 16) {
                    GameIconView(icon: game.icon, size: 76)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Keep Playing")
                            .font(.subheadline)
                            .foregroundStyle(ShellColor.sun)
                        Text(game.displayTitle)
                            .font(.title3.bold())
                            .foregroundStyle(ShellColor.cream)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 0)
                }
                .padding(20)
            } bottom: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(GameStatsStore.playTimeText(entry.playSeconds))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(ShellColor.cream)
                        if let last = entry.lastPlayed {
                            Text(last, format: .relative(presentation: .named))
                                .font(.footnote)
                                .foregroundStyle(ShellColor.cream.opacity(0.75))
                        }
                    }
                    Spacer(minLength: 0)
                    Label("Play", systemImage: "play.fill")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(ShellColor.darkInk)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 11)
                        .background(ShellColor.sun, in: Capsule())
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
        }
        .buttonStyle(LGTiltButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

/// A game of the grid: its icon on a tile of its own color, the title under it.
struct GameTileView: View {
    let game: Game
    @ObservedObject private var stats = GameStatsStore.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(IconColor.of(game) ?? ShellColor.ink)
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    if let icon = game.icon {
                        GameIconView(icon: icon, size: 68)
                    } else {
                        Image(systemName: "gamecontroller.fill")
                            .font(.system(size: 30))
                            .foregroundStyle(ShellColor.cream)
                    }
                }
                .overlay(alignment: .topTrailing) { badge.padding(7) }
            VStack(alignment: .leading, spacing: 2) {
                Text(game.displayTitle)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                HStack(spacing: 5) {
                    CompatibilityBadge(game: game)
                    if !game.publisher.isEmpty {
                        Text(game.publisher)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            .padding(.horizontal, 2)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .contentShape(Rectangle())
    }

    @ViewBuilder private var badge: some View {
        if game.isEncrypted {
            badgeIcon("lock.fill", color: ShellColor.coral).accessibilityLabel("Encrypted")
        } else if stats.isFavorite(game) {
            badgeIcon("star.fill", color: ShellColor.sun).accessibilityLabel("Favorite")
        }
    }

    private func badgeIcon(_ name: String, color: Color) -> some View {
        Image(systemName: name)
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(ShellColor.darkInk)
            .frame(width: 24, height: 24)
            .background(color, in: Circle())
    }
}

/// The library before the first game is added.
struct EmptyLibraryView: View {
    let onImport: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                Clamshell(cornerRadius: 22, hingeHeight: 16) {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(ShellColor.cream)
                        .frame(height: 74)
                        .padding(16)
                } bottom: {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(ShellColor.teal)
                        .frame(width: 96, height: 74)
                        .frame(maxWidth: .infinity)
                        .padding(16)
                }
                .frame(width: 214)
                .accessibilityHidden(true)

                VStack(spacing: 10) {
                    Text("No Games Found")
                        .font(.title2.bold())
                    Text("Tap the + button to add your legally dumped and decrypted 3DS games, or copy them into the ROMs folder in the Files app.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                Button(action: onImport) {
                    Label("Import Games", systemImage: "plus")
                }
                .buttonStyle(ShellButtonStyle())
            }
            .padding(.horizontal, 32)
            .padding(.vertical, 48)
            .frame(maxWidth: .infinity)
        }
        .background(ShellColor.background.ignoresSafeArea())
    }
}

/// A row of the settings menu: what it is and what can be found there.
struct SettingsMenuRow: View {
    let title: LocalizedStringKey
    let detail: LocalizedStringKey
    let systemImage: String

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 2)
        } icon: {
            Image(systemName: systemImage).foregroundStyle(Color.accentColor)
        }
    }
}

extension Game {
    /// The title on one line: 3DS titles often hold a line break.
    var displayTitle: String {
        title.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

/// The average color of a game's icon, worked out once per game.
@MainActor
enum IconColor {
    private static var known: [String: Color] = [:]

    static func of(_ game: Game) -> Color? {
        if let color = known[game.id] { return color }
        guard let image = game.icon?.cgImage else { return nil }
        var pixel = [UInt8](repeating: 0, count: 4)
        guard let context = CGContext(
            data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return nil }
        context.interpolationQuality = .medium
        context.draw(image, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        let average = UIColor(red: CGFloat(pixel[0]) / 255, green: CGFloat(pixel[1]) / 255,
                              blue: CGFloat(pixel[2]) / 255, alpha: 1)
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        average.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        // Averages come out muddy: a bit more color, and neither too dark nor too light.
        let color = Color(hue: hue, saturation: min(saturation * 1.25, 0.8),
                          brightness: min(max(brightness, 0.35), 0.85))
        known[game.id] = color
        return color
    }
}
