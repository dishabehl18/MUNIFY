//
//  MeetingModels.swift
//  MUNIFY
//
//  Participants, chat, chits and polls.
//

import SwiftUI

// MARK: Meeting models

struct Participant: Identifiable {
    let id: UUID
    var name: String
    var role: String
    var approved: Bool
    var isMuted: Bool
    var isCameraOn: Bool
    var handRaised: Bool
    var hue: Double
    var score: Double
    var canVote: Bool
    var country: Country?

    init(
        id: UUID = UUID(),
        name: String,
        role: String,
        approved: Bool = true,
        isMuted: Bool = true,
        isCameraOn: Bool = false,
        handRaised: Bool = false,
        hue: Double = 0.6,
        score: Double = 0,
        canVote: Bool = true,
        country: Country? = nil
    ) {
        self.id = id
        self.name = name
        self.role = role
        self.approved = approved
        self.isMuted = isMuted
        self.isCameraOn = isCameraOn
        self.handRaised = handRaised
        self.hue = hue
        self.score = score
        self.canVote = canVote
        self.country = country
    }

    var isEB: Bool {
        [
            "Chairperson",
            "Vice Chairperson",
            "Rapporteur",
            "Committee Expert",
            "Secretary",
            "Executive Board"
        ].contains(role)
    }

    var color: Color {
        Color(hue: 0.55 + hue.truncatingRemainder(dividingBy: 1) * 0.08, saturation: 0.32, brightness: 0.55)
    }

    var initials: String {
        String(name.prefix(1)).uppercased()
    }

    static let sample: [Participant] = [
        Participant(name: "Parikshit", role: "Chairperson",
                    isCameraOn: true, hue: 0.58),
        Participant(name: "Disha", role: "Vice Chairperson",
                    isCameraOn: true, hue: 0.85),
        Participant(name: "Trisha", role: "Rapporteur",
                    hue: 0.12),
        Participant(name: "Aarav", role: "Delegate",
                    isCameraOn: true, hue: 0.40, country: Country.named("France")),
        Participant(name: "Ananya", role: "Delegate",
                    isCameraOn: true, handRaised: true, hue: 0.95,
                    country: Country.named("India")),
        Participant(name: "Rohan", role: "Delegate",
                    approved: false, hue: 0.70, country: Country.named("Brazil")),
        Participant(name: "Priya", role: "Delegate",
                    approved: false, isCameraOn: true, hue: 0.05,
                    country: Country.named("Germany"))
    ]
}

struct ChatMessage: Identifiable {
    let id = UUID()
    var sender: String
    var message: String
    var recipient: String
    var time = Date()
}

struct Chit: Identifiable {
    let id = UUID()
    var sender: String
    var text: String
    var time = Date()
}

struct Poll: Identifiable {
    let id = UUID()
    var question: String
    var options: [String]
    var votes: [Int]
    var isOpen = true

    init(question: String, options: [String]) {
        self.question = question
        self.options = options
        self.votes = Array(repeating: 0, count: options.count)
    }

    var totalVotes: Int { votes.reduce(0, +) }
}
