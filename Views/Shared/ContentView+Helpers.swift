//
//  ContentView+Helpers.swift
//  MUNIFY
//
//  Small shared view builders and formatting helpers.
//

import SwiftUI

extension ContentView {

    // MARK: - SHARED UI HELPERS

    func backButton(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label("Back", systemImage: "chevron.left")
        }
    }

    func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.caption.bold())
            .tracking(1)
            .foregroundStyle(Theme.textSecondary)
    }


    // MARK: - HELPERS

    var elapsedTime: String {
        formatTime(Int(Date().timeIntervalSince(meetingStart)))
    }

    func formatTime(_ seconds: Int) -> String {
        String(
            format: "%02d:%02d",
            max(0, seconds) / 60,
            max(0, seconds) % 60
        )
    }

    func displayedParticipant(
        _ participant: Participant
    ) -> Participant {
        guard participant.id == myID else {
            return participant
        }

        var copy = participant
        copy.isMuted = !micOn
        copy.isCameraOn = cameraOn
        return copy
    }

    func primaryButton(
        _ title: String,
        color: Color = Theme.blue
    ) -> some View {
        MUNButtonLabel(title, kind: .filled(color))
    }

    /// Full-width primary action with the shared press animation.
    func actionButton(
        _ title: String,
        color: Color = Theme.blue,
        enabled: Bool = true,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            primaryButton(title, color: color)
        }
        .buttonStyle(PressableStyle())
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.5)
    }

    func roundButton(
        icon: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(tint)
                .frame(width: 55, height: 55)
                .background(Theme.card)
                .clipShape(Circle())
        }
    }

    func dockButton(
        icon: String,
        title: String,
        tint: Color = Theme.text,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 19))
                    .foregroundStyle(tint)

                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
    }

    func avatar(
        _ participant: Participant,
        size: CGFloat
    ) -> some View {
        Circle()
            .fill(Theme.navy2)
            .frame(width: size, height: size)
            .overlay {
                Text(participant.initials)
                    .font(.system(size: size * 0.42, weight: .bold))
                    .foregroundStyle(.white)
            }
    }

    func sectionCard<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            MUNSectionTitle(title)

            content()
        }
        .munCard()
    }

    func documentRow(_ title: String) -> some View {
        HStack {
            Image(systemName: "doc.fill")
                .foregroundStyle(Theme.blue)

            Text(title)
                .font(.subheadline)

            Spacer()

            Image(systemName: "arrow.down.circle")
                .foregroundStyle(Theme.textSecondary)
        }
    }

    @ViewBuilder
    var documentsList: some View {
        if committeeDocuments.isEmpty {
            Text("No documents shared yet.")
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
        } else {
            ForEach(Array(committeeDocuments.enumerated()), id: \.offset) { item in
                documentRow(item.element)
            }
        }
    }
}
