//
//  ContentView+SecretaryRoom.swift
//  MUNIFY
//
//  Secretariat meeting dashboard.
//

import SwiftUI

extension ContentView {

    // MARK: - SECRETARY ROOM

    var secretaryDashboard: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("MUNIFY · SECRETARIAT")
                        .font(.caption.bold())
                        .foregroundStyle(Theme.blue)

                    Text(committeeName)
                        .font(.headline)

                    Text("Secretary Dashboard")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }

                Spacer()

                Button("Leave") {
                    showLeaveConfirmation = true
                }
                .foregroundStyle(Theme.red)
            }
            .padding()
            .background(Theme.navy)
            .environment(\.colorScheme, .dark)

            ScrollView {
                VStack(spacing: 15) {
                    ebStatistics

                    sectionCard("COMMITTEE DOCUMENTS") {
                        documentsList
                    }

                    sectionCard("PARTICIPANT DIRECTORY") {
                        ForEach(approvedParticipants) { participant in
                            HStack {
                                avatar(participant, size: 35)
                                Text(participant.name)
                                Spacer()
                                Text(participant.role)
                                    .font(.caption)
                                    .foregroundStyle(Theme.textSecondary)
                            }
                        }
                    }

                    sectionCard("SESSION INFORMATION") {
                        Text("Committee: \(committeeName)")
                        Text("Present participants: \(approvedParticipants.count)")
                        Text("Pending participants: \(pendingParticipants.count)")
                    }
                }
                .padding()
            }

            HStack {
                dockButton(icon: "person.2.fill", title: "People") {
                    showParticipants = true
                }

                dockButton(icon: "message.fill", title: "Chat") {
                    showChat = true
                }

                dockButton(
                    icon: "rectangle.portrait.and.arrow.right",
                    title: "Leave",
                    tint: Theme.red
                ) {
                    showLeaveConfirmation = true
                }
            }
            .padding(.vertical, 12)
            .background(Theme.bar)
        }
    }
}
