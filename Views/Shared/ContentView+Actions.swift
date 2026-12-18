//
//  ContentView+Actions.swift
//  MUNIFY
//
//  State changes: invitations, committee status, joining, timer, polls, chat, leaving.
//

import SwiftUI

extension ContentView {

    // MARK: - COMMITTEE ACTIONS

    func addEBInvitation(to conferenceID: UUID) {
        let cleanEmail = inviteEmail
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        guard (isTestingModeEnabled || (cleanEmail.contains("@") && !cleanEmail.isEmpty)),
              let index = conferences.firstIndex(where: { $0.id == conferenceID }) else { return }

        if let existing = conferences[index].ebInvitations.firstIndex(where: {
            $0.email.caseInsensitiveCompare(cleanEmail) == .orderedSame
        }) {
            // Same person already invited: only re-send if the earlier invite was declined or expired.
            let invitation = conferences[index].ebInvitations[existing]
            if invitation.status == .declined || invitation.isExpired {
                conferences[index].ebInvitations[existing].position = invitePosition
                conferences[index].ebInvitations[existing].status = .pending
                conferences[index].ebInvitations[existing].sentAt = Date()
                Haptics.success()
                inviteEmail = ""
            }
            return
        }

        conferences[index].ebInvitations.append(
            EBInvitation(email: cleanEmail, position: invitePosition))

        Haptics.success()
        inviteEmail = ""
    }

    func resendInvitation(eventID: UUID, invitationID: UUID) {
        guard let eventIndex = conferences.firstIndex(where: { $0.id == eventID }),
              let invitationIndex = conferences[eventIndex].ebInvitations
                .firstIndex(where: { $0.id == invitationID }) else { return }

        conferences[eventIndex].ebInvitations[invitationIndex].status = .pending
        conferences[eventIndex].ebInvitations[invitationIndex].sentAt = Date()
        Haptics.success()
    }

    func updateInvitation(eventID: UUID, invitationID: UUID, status: InvitationState) {
        guard let eventIndex = conferences.firstIndex(where: { $0.id == eventID }),
              let invitationIndex = conferences[eventIndex].ebInvitations
                .firstIndex(where: { $0.id == invitationID }) else { return }

        conferences[eventIndex].ebInvitations[invitationIndex].status = status
    }

    func setMeetingStatus(_ status: MeetingStatus, for id: UUID) {
        guard let index = conferences.firstIndex(where: { $0.id == id }) else { return }
        conferences[index].meetingStatus = status
    }

    /// EB: Chairperson starts the committee, other EB members join once it is live.
    func enterEBMeeting(_ event: Conference, _ invitation: EBInvitation) {
        selectedEBRole = EBRole(rawValue: invitation.position) ?? .chair
        committeeName = event.name
        committeeTopic = event.agenda
        activeConferenceID = event.id
        screen = .preJoin
    }

    /// Secretary opens the committee room from the dashboard.
    func enterSecretaryMeeting(_ event: Conference) {
        committeeName = event.name
        committeeTopic = event.agenda
        activeConferenceID = event.id
        screen = .preJoin
    }

    func currency(_ value: Double) -> String {
        value.formatted(.currency(code: "INR").precision(.fractionLength(0)))
    }


    // MARK: - MEETING ACTIONS

    func tickTimer() {
        guard timerRunning else { return }

        if timerRemaining > 0 {
            timerRemaining -= 1
        }

        if timerRemaining == 0 {
            timerRunning = false
        }
    }

    func admit(_ participant: Participant) {
        Haptics.success()
        guard let index = participants.firstIndex(where: {
            $0.id == participant.id
        }) else { return }

        participants[index].approved = true
    }

    func reject(_ participant: Participant) {
        participants.removeAll {
            $0.id == participant.id
        }

        speakerQueue.removeAll {
            $0 == participant.id
        }
    }

    func toggleHand() {
        Haptics.select()
        guard let index = myIndex else { return }

        participants[index].handRaised.toggle()
        let id = participants[index].id

        if participants[index].handRaised {
            if !speakerQueue.contains(id) {
                speakerQueue.append(id)
            }
        } else {
            speakerQueue.removeAll { $0 == id }
        }
    }

    func callOn(_ participant: Participant) {
        Haptics.tap()
        activeSpeakerID = participant.id

        if let index = participants.firstIndex(where: {
            $0.id == participant.id
        }) {
            participants[index].handRaised = false
        }

        speakerQueue.removeAll {
            $0 == participant.id
        }

        // Fresh speaking time for the next speaker; the EB presses play.
        timerRunning = false
        timerRemaining = timerDuration
    }

    func createPoll() {
        let question = clean(pollQuestion)
        let options = pollOptionsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard !question.isEmpty, options.count >= 2 else { return }

        polls.insert(Poll(question: question, options: options), at: 0)
        pollQuestion = ""
        Haptics.success()
    }

    func closePoll(_ poll: Poll) {
        guard let index = polls.firstIndex(where: { $0.id == poll.id }) else { return }
        polls[index].isOpen = false
    }

    func castVote(_ poll: Poll, option: Int) {
        Haptics.success()

        guard let index = polls.firstIndex(where: { $0.id == poll.id }),
              polls[index].isOpen,
              !votedPollIDs.contains(poll.id),
              polls[index].votes.indices.contains(option) else { return }

        polls[index].votes[option] += 1
        votedPollIDs.insert(poll.id)

        if pendingPoll == nil {
            showPollPopup = false
        }
    }

    func sendMessage() {
        let trimmed = chatText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmed.isEmpty else { return }

        if selectedRole == .delegate && chatMode == .chit {
            chits.insert(Chit(sender: delegateLabelForMe, text: trimmed), at: 0)
            messages.append(
                ChatMessage(sender: name,
                            message: "📝 Chit (POI): \(trimmed)",
                            recipient: "Executive Board"))
        } else {
            messages.append(
                ChatMessage(sender: name, message: trimmed, recipient: chatRecipient))
        }

        chatText = ""
    }

    var delegateLabelForMe: String {
        if let country = selectedCountry { return "\(country.flag) \(country.name) · \(name)" }
        return name
    }

    func saveEvaluation() {
        Haptics.success()
        guard let id = selectedDelegateID else { return }

        savedScores[id] = totalEvaluationScore
        savedRubrics[id] = rubricScores
        savedRemarks[id] = remarkText
        savedAwards[id] = awardSelection

        if let index = participants.firstIndex(where: {
            $0.id == id
        }) {
            participants[index].score = totalEvaluationScore
        }

        showEvaluation = false
    }

    /// Leave the meeting and go back to the role dashboard.
    func leaveMeeting() {
        if let id = myID {
            participants.removeAll { $0.id == id }
            speakerQueue.removeAll { $0 == id }
        }

        myID = nil
        selectedCountry = nil
        activeConferenceID = nil
        if activeSpeakerID != nil && !participants.contains(where: { $0.id == activeSpeakerID }) {
            activeSpeakerID = nil
        }
        screen = .dashboard
    }

    /// Chairperson only: end the committee for everybody, then return to the EB page.
    func endMeetingForAll() {
        if let id = activeConferenceID {
            setMeetingStatus(.ended, for: id)
        }
        timerRunning = false
        activeSpeakerID = nil
        leaveMeeting()
    }
}
