//
//  CommitteeModels.swift
//  MUNIFY
//
//  Committee, registration, EB invitation and payment models.
//

import SwiftUI

// MARK: Committee models

enum VerificationState: String {
    case notSubmitted = "Not submitted"
    case pending = "Pending manual review"
    case approved = "Verified"
    case rejected = "Needs resubmission"
}

enum PaymentState: String {
    case pending = "Pending"
    case held = "Collected · held"
    case released = "Released"
    case refunded = "Refunded"
}

enum InvitationState: String {
    case pending = "Pending"
    case accepted = "Accepted"
    case declined = "Declined"
}

enum MeetingStatus: String {
    case scheduled = "Scheduled"
    case live = "Live"
    case paused = "Paused"
    case ended = "Ended"
}

struct EBInvitation: Identifiable {
    let id = UUID()
    var email: String
    var position: String
    var status: InvitationState = .pending
    var sentAt = Date()

    /// Invitation links sent to EB members expire after 48 hours.
    static let validity: TimeInterval = 48 * 3600

    var expiresAt: Date { sentAt.addingTimeInterval(EBInvitation.validity) }
    var isExpired: Bool { status == .pending && Date() > expiresAt }
}

struct Registration: Identifiable {
    let id = UUID()
    var studentName: String
    var studentID: String
    var role: UserRole
    var portfolio: String
    var amount: Double
    var payment: PaymentState
}

struct Conference: Identifiable {
    let id = UUID()
    var name: String                 // committee name
    var agenda: String
    var organisation: String         // organising committee name
    var backgroundGuide: String?
    var date: Date                   // start date and time
    var endDate: Date
    var registrationDeadline: Date
    var fee: Double
    var meetingStatus: MeetingStatus = .scheduled
    var portfolios: [String] = []    // portfolio matrix (max 40)
    var registrations: [Registration] = []
    var ebInvitations: [EBInvitation] = []
    let linkCode: String = String(
        (0..<6).compactMap { _ in "ABCDEFGHJKLMNPQRSTUVWXYZ23456789".randomElement() })

    /// Committee joining / registration link shared by the Secretary.
    var registrationLink: String { "https://munify.app/register/\(linkCode)" }

    var capacity: Int { portfolios.count }
    var seatsLeft: Int { max(0, portfolios.count - registrations.count) }

    var heldAmount: Double { registrations.filter { $0.payment == .held }.reduce(0) { $0 + $1.amount } }
    var releasedAmount: Double { registrations.filter { $0.payment == .released }.reduce(0) { $0 + $1.amount } }
    var paidCount: Int { registrations.filter { $0.payment == .held || $0.payment == .released }.count }
}

struct InvitationItem: Identifiable {
    let event: Conference
    let invitation: EBInvitation
    var id: UUID { invitation.id }
}

struct MyRegistrationItem: Identifiable {
    let id: UUID
    let conferenceName: String
    let registration: Registration
}
