//
//  ContentView+Participants.swift
//  MUNIFY
//
//  Participant gallery, speaker view and members sheet.
//

import SwiftUI

extension ContentView {

    // MARK: - PARTICIPANT GALLERY

    var participantGallery: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8)
                ],
                spacing: 8
            ) {
                ForEach(approvedParticipants) { participant in
                    ParticipantTile(
                        participant: displayedParticipant(participant),
                        isMe: participant.id == myID,
                        isSpeaking: participant.id == activeSpeakerID
                    )
                }
            }
        }
    }

    var speakerView: some View {
        VStack(spacing: 12) {
            if let speaker = approvedParticipants.first(where: {
                $0.id == activeSpeakerID
            }) ?? approvedParticipants.first {

                ParticipantTile(
                    participant: displayedParticipant(speaker),
                    isMe: speaker.id == myID,
                    isSpeaking: true,
                    height: 260
                )

                Text("Current Speaker: \(speaker.name)")
                    .font(.headline)
            }

            ScrollView(.horizontal) {
                HStack {
                    ForEach(approvedParticipants.filter {
                        $0.id != activeSpeakerID
                    }) { participant in
                        ParticipantTile(
                            participant: displayedParticipant(participant)
                        )
                        .frame(width: 120)
                    }
                }
            }
            .frame(height: 118)
        }
    }

    // MARK: - MEMBERS SHEET (EB · Delegates · Me)

    var participantsSheet: some View {
        NavigationStack {
            List {
                if !pendingParticipants.isEmpty {
                    Section("Waiting Room") {
                        ForEach(pendingParticipants) { participant in
                            HStack {
                                Text(participant.name)
                                Spacer()

                                if isEB {
                                    Button("Admit") {
                                        admit(participant)
                                    }
                                }
                            }
                        }
                    }
                }

                Section("Executive Board") {
                    ForEach(approvedParticipants.filter { $0.isEB && $0.id != myID }) { participant in
                        memberRow(participant)
                    }
                }

                Section("Delegates") {
                    ForEach(approvedParticipants.filter { !$0.isEB && $0.id != myID }) { participant in
                        memberRow(participant)
                    }
                }

                Section("Me") {
                    if let index = myIndex {
                        memberRow(participants[index])
                    }
                }
            }
            .navigationTitle("Members")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        showParticipants = false
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    func memberRow(_ participant: Participant) -> some View {
        HStack(spacing: 10) {
            avatar(participant, size: 35)

            VStack(alignment: .leading) {
                Text(participant.country.map { "\($0.flag) \($0.name)" } ?? participant.name)

                Text(participant.role)
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer()

            if participant.handRaised {
                Image(systemName: "hand.raised.fill").foregroundStyle(Theme.gold)
            }
        }
    }
}
