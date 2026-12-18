//
//  Components.swift
//  MUNIFY
//
//  Reusable UI components (buttons, cards, inputs, logos) and haptics.
//

import SwiftUI
import UIKit

struct MunifyPrimaryButton: View {
    let title: String
    var disabled = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(.headline).foregroundStyle(.white)
                .frame(maxWidth: .infinity).padding(.vertical, 15)
                .background(disabled ? MunifyTheme.blue.opacity(0.4) : MunifyTheme.blue)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .disabled(disabled)
        .buttonStyle(.plain)
    }
}

struct MunifyCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content.munCard(padding: 16)
    }
}

struct LaurelMark: View {
    var body: some View {
        HStack(spacing: -5) {
            Image(systemName: "laurel.leading")
            Image(systemName: "laurel.trailing")
        }
        .font(.system(size: 36, weight: .regular))
        .foregroundStyle(MunifyTheme.gold)
    }
}

// MARK: - LOGO

struct LaurelLogo: View {
    var size: CGFloat = 40
    var tint: Color = Theme.gold

    var body: some View {
        HStack(spacing: -size * 0.08) {
            Image(systemName: "laurel.leading")
            Image(systemName: "laurel.trailing")
        }
        .font(.system(size: size * 0.9, weight: .regular))
        .foregroundStyle(tint)
        .accessibilityHidden(true)
    }
}

// MARK: - INPUTS & BUTTONS

struct MUNInputField: View {
    let title: String
    @Binding var text: String
    var icon: String?

    init(_ title: String, text: Binding<String>, icon: String? = nil) {
        self.title = title
        self._text = text
        self.icon = icon
    }

    var body: some View {
        HStack(spacing: 10) {
            if let icon {
                Image(systemName: icon)
                    .foregroundStyle(Theme.textSecondary)
                    .frame(width: 20)
            }

            TextField(title, text: $text)
                .foregroundStyle(Theme.text)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .munSurface(radius: 12)
    }
}

struct MUNButtonLabel: View {
    enum Kind {
        case accent
        case filled(Color)
    }

    let title: String
    let kind: Kind

    init(_ title: String, kind: Kind = .accent) {
        self.title = title
        self.kind = kind
    }

    private var fill: Color {
        switch kind {
        case .accent: return Theme.blue
        case .filled(let color): return color
        }
    }

    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(fill)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct MUNSectionTitle: View {
    let title: String

    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title.uppercased())
            .font(.caption.bold())
            .tracking(1)
            .foregroundStyle(Theme.textSecondary)
    }
}

struct MUNLoadingIndicator: View {
    var body: some View {
        ProgressView()
            .controlSize(.regular)
            .tint(Theme.blue)
    }
}

struct MUNEmptyState: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 34))
                .foregroundStyle(Theme.textSecondary)

            Text(title)
                .font(.headline)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(30)
    }
}

struct MUNProfileCard: View {
    let name: String
    let subtitle: String
    let initial: String

    var body: some View {
        HStack(spacing: 14) {
            Text(initial)
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(Theme.navy2)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(name).font(.headline)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer()
        }
        .padding(Spacing.l)
    }
}

// MARK: - HAPTICS

enum Haptics {
    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func select() {
        UISelectionFeedbackGenerator().selectionChanged()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
