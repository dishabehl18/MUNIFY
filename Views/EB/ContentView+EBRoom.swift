//
//  ContentView+EBRoom.swift
//  MUNIFY
//
//  EB meeting interface: queue, speakers, timer, polls, chits, marksheet entry.
//

import SwiftUI

extension ContentView {

    // MARK: - EB INTERFACE

    var ebDashboard: some View {
        VStack(spacing: 0) {
            ebHeader

            ScrollView {
                VStack(spacing: 16) {
                    ebStatistics

                    sectionCard("LIVE COMMITTEE ROOM") {
                        participantGallery
                            .frame(height: 370)
                    }

                    waitingRoomCard

                    speakersCard

                    timerCard

                    pollsCard

                    chitsCard

                    evaluationManagementCard

                    sectionCard("COMMITTEE DOCUMENTS") {
                        documentsList
                    }
                }
                .padding(15)
            }

            ebDock
        }
        .background(Theme.bg)
    }

    var ebDock: some View {
        HStack(spacing: 0) {
            dockButton(icon: "person.2.fill", title: "People") {
                showParticipants = true
            }

            dockButton(icon: "message.fill", title: "Chat") {
                showChat = true
            }

            dockButton(icon: "doc.text.fill", title: "Marksheet") {
                if selectedDelegateID == nil {
                    selectedDelegateID = delegates.first?.id
                }

                loadMarksheet()
                showEvaluation = true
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

    var ebHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("MUNIFY · EB CONTROL")
                    .font(.caption.bold())
                    .foregroundStyle(Theme.blue)

                Text(committeeName.isEmpty ? "Committee" : committeeName)
                    .font(.headline)

                Text("\(roleLabel) · LIVE")
                    .font(.caption2)
                    .foregroundStyle(Theme.green)
            }

            Spacer()

            TimelineView(.periodic(from: .now, by: 1)) { _ in
                Text(elapsedTime)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(Theme.textSecondary)
            }

            Button {
                showLeaveConfirmation = true
            } label: {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .foregroundStyle(Theme.red)
                    .padding(10)
                    .munSurface(radius: 8)
            }
        }
        .padding()
        .background(Theme.navy)
        .environment(\.colorScheme, .dark)
    }

    var ebStatistics: some View {
        HStack(spacing: 0) {
            statistic(
                "Present",
                value: "\(approvedParticipants.count)",
                icon: "person.2.fill",
                color: Theme.green
            )

            statistic(
                "Waiting",
                value: "\(pendingParticipants.count)",
                icon: "clock.fill",
                color: Theme.gold
            )

            statistic(
                "Hands Raised",
                value: "\(speakerQueue.count)",
                icon: "hand.raised.fill",
                color: Theme.blue
            )
        }
        .munCard(padding: Spacing.m)
    }

    func statistic(
        _ title: String,
        value: String,
        icon: String,
        color: Color
    ) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundStyle(color)

            Text(value)
                .font(.title2.bold())

            Text(title)
                .font(.caption2)
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    // Delegates queue — first come, first served

    var waitingRoomCard: some View {
        sectionCard("DELEGATES QUEUE · \(pendingParticipants.count)") {
            if pendingParticipants.isEmpty {
                Text("No delegates waiting for approval.")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            } else {
                ForEach(Array(pendingParticipants.enumerated()), id: \.element.id) { item in
                    let participant = item.element

                    HStack(spacing: 10) {
                        Text("\(item.offset + 1).")
                            .font(.caption.bold())
                            .foregroundStyle(Theme.blue)

                        avatar(participant, size: 40)

                        VStack(alignment: .leading) {
                            Text(participant.country.map { "\($0.flag) \($0.name)" } ?? participant.name)
                                .font(.subheadline.bold())

                            Text(participant.name)
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)
                        }

                        Spacer()

                        Button {
                            admit(participant)
                        } label: {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.white)
                                .padding(10)
                                .background(Theme.green)
                                .clipShape(Circle())
                        }

                        Button {
                            reject(participant)
                        } label: {
                            Image(systemName: "xmark")
                                .foregroundStyle(Theme.red)
                                .padding(10)
                                .background(Theme.card)
                                .clipShape(Circle())
                        }
                    }
                }

                Button {
                    for index in participants.indices {
                        if !participants[index].approved {
                            participants[index].approved = true
                        }
                    }
                } label: {
                    primaryButton("Admit All Delegates", color: Theme.green)
                }
                .buttonStyle(PressableStyle())
            }
        }
    }

    // Current speaker (spotlight) + next speakers

    var speakersCard: some View {
        sectionCard("SPEAKERS") {
            if let speaker = participants.first(where: { $0.id == activeSpeakerID }) {
                ParticipantTile(
                    participant: displayedParticipant(speaker),
                    isMe: speaker.id == myID,
                    isSpeaking: true,
                    height: 170
                )

                Button("Clear current speaker") {
                    activeSpeakerID = nil
                }
                .font(.caption.bold())
            } else {
                Text("No speaker has been recognised yet.")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }

            MUNSectionTitle("NEXT SPEAKERS")

            let queued = speakerQueue.compactMap { id in
                participants.first { $0.id == id && $0.approved }
            }

            if queued.isEmpty {
                Text("No delegates have raised their placard.")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            } else {
                ForEach(Array(queued.enumerated()), id: \.element.id) { item in
                    HStack {
                        Text("\(item.offset + 1).")
                            .foregroundStyle(Theme.blue)
                            .font(.caption.bold())

                        avatar(item.element, size: 34)

                        Text(item.element.country.map { "\($0.flag) \($0.name)" } ?? item.element.name)
                            .font(.subheadline)

                        Spacer()

                        Button("Recognise") {
                            callOn(item.element)
                        }
                        .font(.caption.bold())
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
        }
    }

    // Timer: play, pause, edit

    var timerCard: some View {
        sectionCard("TIMER") {
            HStack {
                Text(formatTime(timerRemaining))
                    .font(.system(size: 44, weight: .bold).monospacedDigit())
                    .foregroundStyle(timerRunning && timerRemaining <= 10 ? Theme.red : Theme.text)

                Spacer()

                if let speaker = activeSpeakerName {
                    Text(speaker)
                        .font(.caption.bold())
                        .foregroundStyle(Theme.textSecondary)
                }
            }

            HStack(spacing: 10) {
                Button {
                    if timerRemaining == 0 { timerRemaining = timerDuration }
                    timerRunning.toggle()
                    Haptics.tap()
                } label: {
                    Label(timerRunning ? "Pause" : "Play",
                          systemImage: timerRunning ? "pause.fill" : "play.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(timerRunning ? Theme.gold : Theme.green)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(PressableStyle())

                Button {
                    timerRunning = false
                    timerRemaining = timerDuration
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .font(.subheadline.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .munSurface(radius: 12)
                }
                .buttonStyle(PressableStyle())
            }

            Stepper("Edit time: \(formatTime(timerDuration))", value: $timerDuration, in: 15...900, step: 15)
                .disabled(timerRunning)
                .onChange(of: timerDuration) { _, value in
                    if !timerRunning { timerRemaining = value }
                }
        }
    }

    // Polls: create and view result

    var pollsCard: some View {
        sectionCard("POLLS") {
            MUNInputField("Poll question", text: $pollQuestion, icon: "questionmark.bubble")
            MUNInputField("Options, comma-separated", text: $pollOptionsText, icon: "list.bullet")

            Button {
                createPoll()
            } label: {
                primaryButton("Create poll")
            }
            .buttonStyle(PressableStyle())

            if polls.isEmpty {
                Text("No polls created yet.")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            } else {
                ForEach(polls) { poll in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(poll.question).font(.subheadline.bold())
                            Spacer()
                            statusPill(poll.isOpen ? "Open" : "Closed",
                                       color: poll.isOpen ? Theme.green : Theme.textSecondary)
                        }

                        ForEach(poll.options.indices, id: \.self) { index in
                            VStack(alignment: .leading, spacing: 3) {
                                HStack {
                                    Text(poll.options[index]).font(.caption)
                                    Spacer()
                                    Text("\(poll.votes[index])")
                                        .font(.caption.monospacedDigit())
                                        .foregroundStyle(Theme.textSecondary)
                                }

                                ProgressView(value: Double(poll.votes[index]),
                                             total: Double(max(poll.totalVotes, 1)))
                                    .tint(Theme.blue)
                            }
                        }

                        Text("\(poll.totalVotes) vote\(poll.totalVotes == 1 ? "" : "s")")
                            .font(.caption2)
                            .foregroundStyle(Theme.textSecondary)

                        if poll.isOpen {
                            Button("Close poll") { closePoll(poll) }
                                .font(.caption.bold())
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    // Chits (POIs) sent by delegates

    var chitsCard: some View {
        sectionCard("CHITS RECEIVED · \(chits.count)") {
            if chits.isEmpty {
                Text("No chits received yet.")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            } else {
                ForEach(chits) { chit in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(chit.sender).font(.subheadline.bold())
                        Text(chit.text).font(.caption)
                        Text(chit.time.formatted(date: .omitted, time: .shortened))
                            .font(.caption2)
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
            }
        }
    }

    var evaluationManagementCard: some View {
        sectionCard("DELEGATE MARKSHEET") {
            if delegates.isEmpty {
                Text("No delegates are currently admitted.")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            } else {
                Picker("Select Delegate", selection: $selectedDelegateID) {
                    ForEach(delegates) { participant in
                        Text(participant.name)
                            .tag(Optional(participant.id))
                    }
                }
                .pickerStyle(.menu)

                Button {
                    if selectedDelegateID == nil {
                        selectedDelegateID = delegates.first?.id
                    }

                    loadMarksheet()
                    showEvaluation = true
                } label: {
                    primaryButton("Open Delegate Marksheet")
                }
                .buttonStyle(PressableStyle())

                if let id = selectedDelegateID,
                   let score = savedScores[id] {
                    Text("Saved: \(fmt(score)) / \(fmt(rubricMaxTotal))" +
                         (savedAwards[id].map { $0 == "None" ? "" : " · \($0)" } ?? ""))
                        .font(.caption)
                        .foregroundStyle(Theme.green)
                }
            }
        }
    }
}
