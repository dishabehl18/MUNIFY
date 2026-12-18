//
//  ContentView+DelegateRoom.swift
//  MUNIFY
//
//  Delegate meeting room, dock, controls and poll popup.
//

import SwiftUI

extension ContentView {

    // MARK: - DELEGATE MEETING ROOM

    var delegateMeetingRoom: some View {
        VStack(spacing: 0) {
            delegateHeader

            timerBanner

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("COMMITTEE SESSION")
                        .font(.caption.bold())
                        .foregroundStyle(Theme.textSecondary)

                    Spacer()

                    Text("\(approvedParticipants.count) participants")
                        .font(.caption)
                        .foregroundStyle(Theme.green)
                }

                Picker("Layout", selection: $selectedView) {
                    Text("Gallery").tag("Gallery")
                    Text("Speaker").tag("Speaker")
                }
                .pickerStyle(.segmented)

                if selectedView == "Gallery" {
                    participantGallery
                } else {
                    speakerView
                }
            }
            .padding(12)
            .frame(maxHeight: .infinity)

            delegateDock
        }
        .background(Theme.bg)
    }

    var delegateHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(committeeName.isEmpty ? "Committee" : committeeName)
                    .font(.headline)

                Text("DELEGATE SESSION · \(attendance == .presentAndVoting ? "VOTING" : "PRESENT")")
                    .font(.caption2.bold())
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
                Text("Leave")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(9)
                    .background(Theme.red)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding()
        .background(Theme.navy)
        .environment(\.colorScheme, .dark)
    }

    /// Shared speaker timer, controlled by the Executive Board.
    var timerBanner: some View {
        HStack {
            Image(systemName: timerRunning ? "timer" : "pause.circle")

            Text(activeSpeakerName.map { "SPEAKING: \($0.uppercased())" } ?? "SPEAKER TIMER")
                .font(.caption.bold())
                .lineLimit(1)

            Spacer()

            Text(formatTime(timerRemaining))
                .font(.headline.monospacedDigit())
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .foregroundStyle(.white)
        .background(timerRunning ? (timerRemaining <= 10 ? Theme.red : Theme.green) : Theme.tile)
    }

    // MARK: - DELEGATE DOCK

    var delegateDock: some View {
        HStack(spacing: 0) {
            dockButton(
                icon: micOn ? "mic.fill" : "mic.slash.fill",
                title: micOn ? "Mute" : "Unmute",
                tint: micOn ? Theme.text : Theme.red
            ) {
                micOn.toggle()
            }

            dockButton(
                icon: cameraOn ? "video.fill" : "video.slash.fill",
                title: "Video"
            ) {
                cameraOn.toggle()
            }

            dockButton(
                icon: myHandRaised ? "hand.raised.fill" : "hand.raised",
                title: myHandRaised ? "Lower" : "Placard",
                tint: myHandRaised ? Theme.gold : Theme.text
            ) {
                toggleHand()
            }

            dockButton(icon: "message.fill", title: "Chat") {
                showChat = true
            }

            dockButton(icon: "person.2.fill", title: "People") {
                showParticipants = true
            }

            dockButton(icon: "slider.horizontal.3", title: "More") {
                showControls = true
            }
        }
        .padding(.vertical, 12)
        .background(Theme.bar)
    }

    var delegateControls: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 15) {
                    sectionCard("POLLS") {
                        if let poll = pendingPoll {
                            Text(poll.question).font(.headline)

                            Button {
                                showControls = false
                                showPollPopup = true
                            } label: {
                                primaryButton("Vote now")
                            }
                            .buttonStyle(PressableStyle())
                        } else if selectedRole == .delegate && !(myIndex.map { participants[$0].canVote } ?? false) {
                            Text("You joined as Present, so you can't vote on polls.")
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)
                        } else {
                            Text("No open polls right now.")
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }

                    sectionCard("SHARED DOCUMENTS") {
                        documentsList
                    }

                    sectionCard("MEETING SETTINGS") {
                        Toggle("Live captions", isOn: $captionsOn)
                    }
                }
                .padding()
            }
            .background(Theme.bg)
            .navigationTitle("Delegate Controls")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        showControls = false
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - POLL POPUP (delegate)

    var pollPopup: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                if let poll = pendingPoll {
                    Text(poll.question)
                        .font(.title2.bold())

                    ForEach(poll.options.indices, id: \.self) { index in
                        Button {
                            castVote(poll, option: index)
                        } label: {
                            primaryButton(poll.options[index])
                        }
                        .buttonStyle(PressableStyle())
                    }
                } else {
                    Label("Your vote has been recorded.", systemImage: "checkmark.circle.fill")
                        .font(.headline)
                        .foregroundStyle(Theme.green)
                }

                Spacer()
            }
            .padding(22)
            .background(Theme.bg)
            .navigationTitle("Vote for poll")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(pendingPoll == nil ? "Done" : "Later") { showPollPopup = false }
                }
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .dynamicTypeSize(textSizes[textSizeStep])
        .presentationDetents([.medium])
    }
}
