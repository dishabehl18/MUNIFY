//
//  ContentView+EBHome.swift
//  MUNIFY
//
//  EB dashboard: invitations and scheduled committees.
//

import SwiftUI

extension ContentView {

    // MARK: EB home

    var ebHomeDashboard: some View {
        let invitations = myInvitations
        let pending = invitations.filter { $0.invitation.status == .pending }
        let accepted = invitations.filter {
            $0.invitation.status == .accepted && $0.event.meetingStatus != .ended
        }

        return ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                pageHeading("Executive Board", subtitle: "Your invitations and scheduled committees")

                sectionHeader("Pending invitations")
                if pending.isEmpty {
                    emptyState("No pending invitations",
                               detail: "Invitations from committee secretariats will appear here.",
                               icon: "envelope")
                } else {
                    ForEach(pending) { item in
                        ebInvitationCardM(item)
                    }
                }

                sectionHeader("Scheduled committees")
                if accepted.isEmpty {
                    emptyState("No scheduled committees",
                               detail: "Accept an invitation to become part of its Executive Board.",
                               icon: "calendar")
                } else {
                    ForEach(accepted) { item in
                        ebMeetingCardM(item)
                    }
                }
            }.padding(20)
        }.background(MunifyTheme.background)
    }

    func ebInvitationCardM(_ item: InvitationItem) -> some View {
        let invitation = item.invitation

        return MunifyCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(item.event.name).font(.headline)

                Text("\(invitation.position) · \(item.event.organisation)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text("Agenda: \(item.event.agenda)")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Label(item.event.date.formatted(date: .long, time: .shortened), systemImage: "calendar")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if invitation.isExpired {
                    Label("This invitation link expired. Ask the Secretary to send it again.",
                          systemImage: "clock.badge.exclamationmark")
                        .font(.caption)
                        .foregroundStyle(Theme.red)
                } else {
                    Label("Link expires \(invitation.expiresAt.formatted(date: .abbreviated, time: .shortened))",
                          systemImage: "hourglass")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack {
                        Button("Accept") {
                            updateInvitation(eventID: item.event.id, invitationID: invitation.id, status: .accepted)
                        }
                        .buttonStyle(.borderedProminent)

                        Button("Decline", role: .destructive) {
                            updateInvitation(eventID: item.event.id, invitationID: invitation.id, status: .declined)
                        }
                        .buttonStyle(.bordered)
                    }

                    Text("Declining notifies the Secretary, who can send the invitation again.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    func ebMeetingCardM(_ item: InvitationItem) -> some View {
        let event = item.event
        let invitation = item.invitation
        let isChair = invitation.position == EBRole.chair.rawValue

        return MunifyCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(event.name).font(.headline)
                    Spacer()
                    statusPill(event.meetingStatus.rawValue, color: statusColor(event.meetingStatus))
                }

                Text("\(invitation.position) · \(event.organisation)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Label(event.date.formatted(date: .long, time: .shortened), systemImage: "calendar")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                switch event.meetingStatus {
                case .scheduled:
                    if isChair {
                        MunifyPrimaryButton(title: "Start committee") {
                            enterEBMeeting(event, invitation)
                        }
                    } else {
                        Label("Waiting for the Chairperson to start the committee",
                              systemImage: "hourglass")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                case .live:
                    Text("Registered delegates: \(event.registrations.count)")
                        .font(.subheadline.bold())

                    MunifyPrimaryButton(title: "Join committee") {
                        enterEBMeeting(event, invitation)
                    }

                    if isChair {
                        HStack {
                            Button("Pause") { setMeetingStatus(.paused, for: event.id) }
                                .buttonStyle(.bordered)
                            Button("End session", role: .destructive) { setMeetingStatus(.ended, for: event.id) }
                                .buttonStyle(.bordered)
                        }
                    }

                case .paused:
                    Label("Session paused", systemImage: "pause.circle.fill")
                        .foregroundStyle(MunifyTheme.gold)

                    if isChair {
                        Button("Resume session") { setMeetingStatus(.live, for: event.id) }
                            .buttonStyle(.borderedProminent)
                    }

                    MunifyPrimaryButton(title: "Join committee") {
                        enterEBMeeting(event, invitation)
                    }

                case .ended:
                    Label("Session ended", systemImage: "checkmark.seal.fill")
                        .foregroundStyle(.secondary)
                }

                Text("Payment and sensitive Secretary information are not available to EB members.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
