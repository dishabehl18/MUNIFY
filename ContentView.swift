//
//  ContentView.swift
//  MUNIFY
//
//  Root view: all @State, derived values and the screen router (body).
//  Everything else lives in ContentView+*.swift extensions, grouped by role / screen:
//
//    Auth ............ login, student verification, role selection
//    Delegate ........ discover, view committee, register, pay
//    Secretary ....... create committee, portfolio matrix, details, EB invites
//    EBHome .......... EB invitations and committee cards
//    JoinMeeting ..... mic & camera check, join, waiting room
//    DelegateRoom .... delegate meeting room, dock, controls, poll popup
//    EBRoom .......... EB interface (queue, speakers, timer, polls, chits)
//    SecretaryRoom ... secretariat meeting dashboard
//    Participants .... gallery, speaker view, members sheet
//    Chat ............ messages, chits, document upload
//    Marksheet ....... delegate evaluation
//    Actions ......... committee and meeting state changes
//    Profile ......... profile & settings sheet
//    Dashboards ...... Secretary / EB navigation shell, shared dashboard bits
//    Helpers ......... small shared view builders
//

import SwiftUI
import UIKit
import PhotosUI
import UniformTypeIdentifiers
import Combine

// MARK: - MAIN CONTENT VIEW
struct ContentView: View {

    // Navigation
    @State var screen: AppScreen = .onboarding

    // User
    @State var name = ""
    @State var email = ""
    @State var selectedRole: UserRole = .delegate
    @State var selectedEBRole: EBRole = .chair

    // Verification
    @State var studentID = ""
    @State var college = ""
    @State var verification: VerificationState = .notSubmitted
    @State var idPhoto: PhotosPickerItem?
    @State var hasIDPhoto = false

    // Active committee / meeting context
    @State var committeeName = ""
    @State var committeeTopic = ""
    @State var activeConferenceID: UUID?
    @State var selectedCountry: Country?
    @State var attendance: AttendanceMode = .presentAndVoting
    @State var participants = Participant.sample
    @State var myID: UUID?

    // Committees (Secretary-created)
    @State var conferences: [Conference] = []
    @State var selectedConferenceID: UUID?
    @State var inviteEmail = ""
    @State var invitePosition = EBRole.chair.rawValue

    // Delegate discover / registration flow
    @State var discoverSearch = ""
    @State var discoverSort: DiscoverSort = .recommended
    @State var viewedConferenceID: UUID?
    @State var flowStep = 0               // 0 view · 1 register · 2 review & pay · 3 done
    @State var portfolioChoices: [UUID: String] = [:]
    @State var portfolioSearch = ""

    // Secretary: committee creation form
    @State var eventName = ""
    @State var agenda = ""
    @State var organisation = ""
    @State var backgroundGuideName: String?
    @State var eventDate = Calendar.current.date(byAdding: .day, value: 30, to: .now) ?? .now
    @State var eventEndDate = Calendar.current.date(byAdding: .day, value: 31, to: .now) ?? .now
    @State var registrationDeadline = Calendar.current.date(byAdding: .day, value: 20, to: .now) ?? .now
    @State var registrationFee = ""
    @State var portfolioSelection: Set<String> = []
    @State var matrixSearch = ""

    // Meeting
    @State var meetingStart = Date()
    @State var micOn = false
    @State var cameraOn = true
    @State var captionsOn = true
    @State var selectedView = "Gallery"

    // Speakers
    @State var speakerQueue: [UUID] = []
    @State var activeSpeakerID: UUID?

    // Timer (play / pause / edit)
    @State var timerDuration = 90
    @State var timerRemaining = 90
    @State var timerRunning = false

    // Polls
    @State var polls: [Poll] = []
    @State var votedPollIDs: Set<UUID> = []
    @State var pollQuestion = ""
    @State var pollOptionsText = "Yes, No, Abstain"

    // Chat, chits & documents
    @State var messages: [ChatMessage] = [
        ChatMessage(
            sender: "Parikshit",
            message: "Welcome delegates. The committee will come to order shortly.",
            recipient: "Everyone"
        )
    ]
    @State var chatText = ""
    @State var chatRecipient = "Everyone"
    @State var chatMode: ChatMode = .message
    @State var chits: [Chit] = []
    @State var uploadedDocuments: [String] = []

    // Evaluation
    @State var selectedDelegateID: UUID?
    @State var rubricScores: [String: Double] = [:]
    @State var rubricMaxes: [String: Double] = [:]
    @State var savedScores: [UUID: Double] = [:]
    @State var savedRubrics: [UUID: [String: Double]] = [:]
    @State var savedRemarks: [UUID: String] = [:]
    @State var savedAwards: [UUID: String] = [:]
    @State var remarkText = ""
    @State var awardSelection = "None"

    // Sheets
    @State var showChat = false
    @State var showParticipants = false
    @State var showEvaluation = false
    @State var showLeaveConfirmation = false
    @State var showControls = false
    @State var showProfile = false
    @State var showCreateConference = false
    @State var showMeetingDetails = false
    @State var showCommitteeFlow = false
    @State var showPollPopup = false
    @State var showGuideImporter = false
    @State var showDocumentImporter = false

    // Settings
    @AppStorage("isDarkMode") var isDarkMode = false
    @AppStorage("textSizeStep") var textSizeStep = 1   // 0...4

    #if DEBUG
    @AppStorage("munify.testingModeEnabled") var testingModeEnabled = false
    #endif

    /// Testing overrides are compiled out of release behavior.
    var isTestingModeEnabled: Bool {
        #if DEBUG
        return testingModeEnabled
        #else
        return false
        #endif
    }

    let textSizes: [DynamicTypeSize] =
        [.small, .medium, .large, .xLarge, .xxLarge]

    let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    /// Portfolio matrix cap per committee.
    let maxPortfolios = 40

    /// Marksheet columns from the workflow: GSL, POI, MOD, Lobbying, Chit (POI, Reply, Substantive).
    let rubricSections: [RubricSection] = [
        RubricSection(title: "Speeches", items: [
            RubricItem(key: "GSL",  title: "GSL", max: 10),
            RubricItem(key: "POI",  title: "POI", max: 5),
            RubricItem(key: "MOD",  title: "MOD", max: 10)
        ]),
        RubricSection(title: "Lobbying", items: [
            RubricItem(key: "LOBBY", title: "Lobbying", max: 10)
        ]),
        RubricSection(title: "Chit", items: [
            RubricItem(key: "CHIT_POI",   title: "POI",         max: 5),
            RubricItem(key: "CHIT_REPLY", title: "Reply",       max: 5),
            RubricItem(key: "CHIT_SUB",   title: "Substantive", max: 10)
        ])
    ]

    let awardOptions = [
        "None", "Best Delegate", "High Commendation",
        "Special Mention", "Verbal Mention"
    ]

    func maxFor(_ item: RubricItem) -> Double {
        rubricMaxes[item.key] ?? item.max
    }

    var rubricMaxTotal: Double {
        rubricSections.flatMap(\.items).reduce(0) { $0 + maxFor($1) }
    }

    // MARK: - DERIVED VALUES

    var isEB: Bool { selectedRole == .eb }
    var isSecretary: Bool { selectedRole == .secretary }

    var roleLabel: String {
        if selectedRole == .eb && activeConferenceID != nil {
            return selectedEBRole.rawValue
        }
        return selectedRole.rawValue
    }

    var myIndex: Int? {
        participants.firstIndex { $0.id == myID }
    }

    var iAmApproved: Bool {
        guard let index = myIndex else { return false }
        return participants[index].approved
    }

    var waitingQueue: [Participant] {
        participants.filter { !$0.approved }
    }

    var queuePosition: Int {
        (waitingQueue.firstIndex { $0.id == myID } ?? 0) + 1
    }

    var myHandRaised: Bool {
        guard let index = myIndex else { return false }
        return participants[index].handRaised
    }

    var approvedParticipants: [Participant] {
        participants.filter { $0.approved }
    }

    var pendingParticipants: [Participant] {
        participants.filter { !$0.approved && $0.id != myID }
    }

    var delegates: [Participant] {
        approvedParticipants.filter { !$0.isEB }
    }

    var totalEvaluationScore: Double {
        rubricSections.flatMap(\.items).reduce(0) {
            $0 + min(rubricScores[$1.key] ?? 0, maxFor($1))
        }
    }

    var userInitial: String {
        String(name.trimmingCharacters(in: .whitespaces).prefix(1)).uppercased()
    }

    var firstName: String {
        name.split(separator: " ").first.map(String.init) ?? "Delegate"
    }

    var selectedConference: Conference? {
        conferences.first { $0.id == selectedConferenceID }
    }

    var viewedConference: Conference? {
        conferences.first { $0.id == viewedConferenceID }
    }

    var activeConference: Conference? {
        conferences.first { $0.id == activeConferenceID }
    }

    var canEndMeeting: Bool {
        selectedRole == .eb && selectedEBRole == .chair && activeConferenceID != nil
    }

    var myInvitations: [InvitationItem] {
        let mine = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return conferences.flatMap { event in
            event.ebInvitations
                .filter { $0.email.caseInsensitiveCompare(mine) == .orderedSame }
                .map { InvitationItem(event: event, invitation: $0) }
        }
    }

    var myRegistrations: [MyRegistrationItem] {
        conferences.flatMap { event in
            event.registrations
                .filter { $0.studentID == studentID && $0.studentName == name }
                .map { MyRegistrationItem(id: $0.id, conferenceName: event.name, registration: $0) }
        }
    }

    var committeeDocuments: [String] {
        var docs: [String] = []
        if let guide = activeConference?.backgroundGuide { docs.append(guide) }
        docs.append(contentsOf: uploadedDocuments)
        return docs
    }

    /// The first open poll this delegate may still vote on.
    var pendingPoll: Poll? {
        guard selectedRole == .delegate,
              let index = myIndex,
              participants[index].approved,
              participants[index].canVote else { return nil }
        return polls.first { $0.isOpen && !votedPollIDs.contains($0.id) }
    }

    var activeSpeakerName: String? {
        participants.first { $0.id == activeSpeakerID }?.name
    }

    // MARK: - BODY

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            switch screen {
            case .onboarding:
                onboardingView

            case .verification:
                verificationView

            case .roleSelect:
                roleSelectView

            case .dashboard:
                if selectedRole == .delegate {
                    homeTab
                } else {
                    roleDashboard
                }

            case .preJoin:
                preJoinView

            case .waiting:
                waitingRoom

            case .delegateRoom:
                delegateMeetingRoom

            case .ebRoom:
                ebDashboard

            case .secretaryRoom:
                secretaryDashboard
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .dynamicTypeSize(textSizes[textSizeStep])
        .tint(Theme.blue)
        .foregroundStyle(Theme.text)
        .onReceive(ticker) { _ in tickTimer() }
        .onChange(of: pendingPoll?.id) { _, id in
            if id != nil { showPollPopup = true }
        }

        .sheet(isPresented: $showChat) { chatSheet }
        .sheet(isPresented: $showParticipants) { participantsSheet }
        .sheet(isPresented: $showEvaluation) { evaluationSheet }
        .sheet(isPresented: $showControls) { delegateControls }
        .sheet(isPresented: $showProfile) { profileSheet }
        .sheet(isPresented: $showCreateConference) { createConferenceSheet }
        .sheet(isPresented: $showMeetingDetails) { meetingDetailsSheet }
        .sheet(isPresented: $showCommitteeFlow) { committeeFlowSheet }
        .sheet(isPresented: $showPollPopup) { pollPopup }

        .confirmationDialog(
            "Leave this committee?",
            isPresented: $showLeaveConfirmation,
            titleVisibility: .visible
        ) {
            Button("Leave meeting", role: .destructive) {
                leaveMeeting()
            }

            if canEndMeeting {
                Button("End meeting for everyone", role: .destructive) {
                    endMeetingForAll()
                }
            }

            Button("Cancel", role: .cancel) { }
        }
    }
}

// MARK: - PREVIEW

#Preview {
    ContentView()
}
