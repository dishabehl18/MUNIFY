//
//  ContentView+JoinMeeting.swift
//  MUNIFY
//
//  Attendance + mic/camera check, joining and the waiting room.
//

import SwiftUI

extension ContentView {

    // MARK: - PRE-JOIN: ATTENDANCE + MIC & CAMERA

    var canJoin: Bool {
        isTestingModeEnabled || (
            !name.trimmingCharacters(in: .whitespaces).isEmpty && roleReady
        )
    }

    /// Delegates must hold a registered country.
    var roleReady: Bool {
        isTestingModeEnabled || !(selectedRole == .delegate && selectedCountry == nil)
    }

    var joinButtonTitle: String {
        if selectedRole == .delegate, let country = selectedCountry {
            return "Join as \(country.flag) \(country.name)"
        }
        if selectedRole == .eb, selectedEBRole == .chair, activeConference?.meetingStatus == .scheduled {
            return "Start committee as \(roleLabel)"
        }
        return "Join as \(roleLabel)"
    }

    var preJoinView: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                backButton {
                    activeConferenceID = nil
                    screen = .dashboard
                }

                Text("Ready to join?")
                    .font(.largeTitle.bold())

                Text("Give microphone and camera access before you enter \(committeeName.isEmpty ? "the committee" : committeeName).")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)

                if selectedRole == .delegate {
                    fieldLabel("ATTENDANCE")

                    Picker("Attendance", selection: $attendance) {
                        ForEach(AttendanceMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(attendance == .presentAndVoting
                         ? "You can vote on polls during the session."
                         : "You will attend without voting rights.")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }

                devicePreview

                Button {
                    joinMeeting()
                } label: {
                    primaryButton(joinButtonTitle)
                }
                .buttonStyle(PressableStyle())
                .disabled(!canJoin)
                .opacity(canJoin ? 1 : 0.5)
            }
            .padding(22)
        }
    }

    var devicePreview: some View {
        VStack(spacing: 14) {
            ParticipantTile(
                participant: Participant(
                    name: name.isEmpty ? "You" : name,
                    role: roleLabel,
                    isMuted: !micOn,
                    isCameraOn: cameraOn,
                    country: selectedRole == .delegate ? selectedCountry : nil
                ),
                isMe: true,
                height: 200
            )

            HStack(spacing: 10) {
                deviceToggle(
                    on: cameraOn,
                    onIcon: "video.fill", offIcon: "video.slash.fill",
                    onTitle: "Camera on", offTitle: "Camera off"
                ) { cameraOn.toggle() }

                deviceToggle(
                    on: micOn,
                    onIcon: "mic.fill", offIcon: "mic.slash.fill",
                    onTitle: "Mic on", offTitle: "Mic off"
                ) { micOn.toggle() }
            }
        }
    }

    func deviceToggle(
        on: Bool,
        onIcon: String, offIcon: String,
        onTitle: String, offTitle: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(on ? onTitle : offTitle, systemImage: on ? onIcon : offIcon)
                .font(.subheadline.bold())
                .foregroundStyle(on ? Theme.text : Theme.red)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(PressableStyle())
    }

    // MARK: - JOIN MEETING

    func joinMeeting() {
        guard canJoin else { return }

        // The Chairperson starting the committee makes it live for everyone.
        if isEB, selectedEBRole == .chair,
           let id = activeConferenceID,
           activeConference?.meetingStatus == .scheduled {
            setMeetingStatus(.live, for: id)
        }

        if let oldID = myID {
            participants.removeAll { $0.id == oldID }
        }

        let newParticipant = Participant(
            name: name,
            role: roleLabel,
            approved: isEB || isSecretary,
            isMuted: !micOn,
            isCameraOn: cameraOn,
            hue: 0.08,
            canVote: selectedRole == .delegate ? attendance == .presentAndVoting : false,
            country: selectedRole == .delegate ? selectedCountry : nil
        )

        myID = newParticipant.id

        if newParticipant.approved {
            participants.insert(newParticipant, at: 0)
        } else {
            participants.append(newParticipant)   // first come, first served
        }

        meetingStart = Date()

        speakerQueue = participants
            .filter { $0.handRaised }
            .map { $0.id }

        if isEB {
            screen = .ebRoom
        } else if isSecretary {
            screen = .secretaryRoom
        } else {
            screen = .waiting
        }
    }

    // MARK: - WAITING ROOM

    var waitingRoom: some View {
        VStack(spacing: 24) {
            Spacer()

            if let index = myIndex {
                ParticipantTile(
                    participant: displayedParticipant(participants[index]),
                    isMe: true
                )
                .frame(width: 240)
            }

            VStack(spacing: 8) {
                Text(committeeName.isEmpty ? "Committee" : committeeName)
                    .font(.title2.bold())

                VStack(spacing: 2) {
                    Text("YOUR POSITION IN THE QUEUE")
                        .font(.caption.bold())
                        .tracking(1)
                        .foregroundStyle(Theme.textSecondary)

                    Text("#\(queuePosition)")
                        .font(.system(size: 48, weight: .heavy))

                    Text("\(waitingQueue.count) waiting in total")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
                .padding(.vertical, 6)

                MUNLoadingIndicator()

                Text("Waiting for the Executive Board to admit you.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 25) {
                roundButton(
                    icon: micOn ? "mic.fill" : "mic.slash.fill",
                    tint: micOn ? Theme.text : Theme.red
                ) {
                    micOn.toggle()
                }

                roundButton(
                    icon: cameraOn ? "video.fill" : "video.slash.fill",
                    tint: cameraOn ? Theme.text : Theme.red
                ) {
                    cameraOn.toggle()
                }
            }

            Spacer()

            Button("Preview Delegate Interface (Demo)") {
                if let index = myIndex {
                    participants[index].approved = true
                }
                screen = .delegateRoom
            }
            .font(.caption)
            .foregroundStyle(Theme.blue)

            Button("Leave Waiting Room") {
                leaveMeeting()
            }
            .foregroundStyle(Theme.red)
        }
        .padding(25)
        .onChange(of: iAmApproved) { _, approved in
            if approved { screen = .delegateRoom }   // admitted: enter the meeting
        }
    }
}
