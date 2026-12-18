//
//  ParticipantTile.swift
//  MUNIFY
//
//  Video-style tile used in the committee room galleries.
//

import SwiftUI

// MARK: - PARTICIPANT TILE

struct ParticipantTile: View {
    let participant: Participant
    var isMe = false
    var isSpeaking = false
    var height: CGFloat = 118

    private var label: String {
        let base = participant.country.map { "\($0.flag) \($0.name)" } ?? participant.name
        return isMe ? "\(base) (You)" : base
    }

    var body: some View {
        ZStack {
            if participant.isCameraOn {
                Theme.navy2

                Image(systemName: "person.fill")
                    .font(.system(size: height * 0.38))
                    .foregroundStyle(.white.opacity(0.18))
            } else {
                Theme.tile

                Circle()
                    .fill(Theme.navy2)
                    .frame(width: height * 0.44, height: height * 0.44)
                    .overlay {
                        Text(participant.initials)
                            .font(.system(size: height * 0.18, weight: .bold))
                            .foregroundStyle(.white)
                    }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: Radius.m, style: .continuous))
        .overlay(alignment: .bottomLeading) {
            HStack(spacing: 5) {
                if participant.isMuted {
                    Image(systemName: "mic.slash.fill")
                        .foregroundStyle(Theme.error)
                }

                Text(label)
                    .lineLimit(1)

                if participant.isEB {
                    Image(systemName: "star.fill")
                        .foregroundStyle(Theme.gold)
                }
            }
            .font(.caption2.bold())
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(Theme.navy.opacity(0.85))
            .clipShape(Capsule())
            .padding(7)
        }
        .overlay(alignment: .topTrailing) {
            if participant.handRaised {
                Image(systemName: "hand.raised.fill")
                    .font(.caption)
                    .foregroundStyle(Theme.gold)
                    .padding(7)
                    .background(Theme.navy.opacity(0.85))
                    .clipShape(Circle())
                    .padding(7)
            }
        }
        .overlay {
            RoundedRectangle(cornerRadius: Radius.m, style: .continuous)
                .stroke(isSpeaking ? Theme.gold : .clear, lineWidth: 2.5)
        }
    }
}
