//
//  ContentView+Secretary.swift
//  MUNIFY
//
//  Secretary dashboard: committee cards, create committee, portfolio matrix, committee details.
//

import SwiftUI
import UIKit
import UniformTypeIdentifiers

extension ContentView {

    // MARK: Secretary home

    var secretaryHomeDashboard: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                pageHeading("Secretary dashboard", subtitle: "Create and manage your committees")

                MunifyPrimaryButton(title: "Create a committee", action: {
                    resetEventForm()
                    showCreateConference = true
                })

                sectionHeader("Your committees")

                if conferences.isEmpty {
                    emptyState("No committees yet",
                               detail: "Create your first committee to share its registration link and manage registrations.",
                               icon: "calendar.badge.plus")
                } else {
                    ForEach(conferences) { event in
                        secretaryConferenceCard(event)
                    }
                }
            }.padding(20)
        }.background(MunifyTheme.background)
    }

    func secretaryConferenceCard(_ event: Conference) -> some View {
        let attention = event.ebInvitations.filter { $0.status == .declined || $0.isExpired }.count

        return MunifyCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(event.name).font(.headline)
                    Spacer()
                    statusPill(event.meetingStatus.rawValue, color: statusColor(event.meetingStatus))
                }

                Text(event.organisation)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Label(event.date.formatted(date: .abbreviated, time: .shortened), systemImage: "calendar")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack {
                    Label("\(event.registrations.count) / \(event.capacity) registered", systemImage: "person.2.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Spacer()

                    Text(currency(event.fee)).font(.subheadline.bold())
                }

                if attention > 0 {
                    Label("\(attention) EB invitation\(attention == 1 ? "" : "s") declined or expired. Send again from details.",
                          systemImage: "bell.badge.fill")
                        .font(.caption)
                        .foregroundStyle(Theme.gold)
                }

                registrationLinkRow(event)

                HStack(spacing: 10) {
                    Button {
                        selectedConferenceID = event.id
                        inviteEmail = ""
                        showMeetingDetails = true
                    } label: {
                        Label("Details", systemImage: "arrow.up.right.square")
                            .font(.subheadline.bold())
                            .frame(maxWidth: .infinity).padding(12)
                            .background(MunifyTheme.surfaceAlt)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(PressableStyle())

                    Button {
                        enterSecretaryMeeting(event)
                    } label: {
                        Label("Committee room", systemImage: "video.fill")
                            .font(.subheadline.bold())
                            .foregroundStyle(Theme.blue)
                            .frame(maxWidth: .infinity).padding(12)
                            .background(Theme.blue.opacity(0.10))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(PressableStyle())
                }
            }
        }
    }

    func registrationLinkRow(_ event: Conference) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "link").foregroundStyle(Theme.blue)

            Text(event.registrationLink)
                .font(.caption.monospaced())
                .lineLimit(1)
                .truncationMode(.middle)

            Spacer()

            Button {
                UIPasteboard.general.string = event.registrationLink
                Haptics.success()
            } label: {
                Image(systemName: "doc.on.doc")
                    .foregroundStyle(Theme.blue)
            }

            ShareLink(item: event.registrationLink) {
                Image(systemName: "square.and.arrow.up")
                    .foregroundStyle(Theme.blue)
            }
        }
        .padding(10)
        .munSurface(radius: 10)
    }


    // MARK: - SECRETARY: CREATE COMMITTEE

    func clean(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canCreateEvent: Bool {
        isTestingModeEnabled || (
            !clean(eventName).isEmpty &&
            !clean(agenda).isEmpty &&
            !clean(organisation).isEmpty &&
            (Double(registrationFee) ?? 0) > 0 &&
            eventEndDate >= eventDate &&
            !portfolioSelection.isEmpty
        )
    }

    var createConferenceSheet: some View {
        NavigationStack {
            Form {
                Section("Committee creation") {
                    TextField("Committee name *", text: $eventName)
                    TextField("Agenda *", text: $agenda)
                    TextField("Organising committee name *", text: $organisation)

                    Button {
                        showGuideImporter = true
                    } label: {
                        Label(backgroundGuideName ?? "Upload background guide",
                              systemImage: backgroundGuideName == nil ? "doc.badge.plus" : "checkmark.seal.fill")
                    }
                }
                .listRowBackground(Theme.card)

                Section("Committee scheduling") {
                    if isTestingModeEnabled {
                        DatePicker("Start date and time *", selection: $eventDate)
                        DatePicker("End date and time *", selection: $eventEndDate)
                        DatePicker("Registration deadline *", selection: $registrationDeadline)
                    } else {
                        DatePicker("Start date and time *", selection: $eventDate)
                        DatePicker("End date and time *", selection: $eventEndDate, in: eventDate...)
                        DatePicker("Registration deadline *", selection: $registrationDeadline, in: Date()...)
                    }
                }
                .listRowBackground(Theme.card)

                Section("Fee details") {
                    TextField("Registration fee (INR) *", text: $registrationFee)
                        .keyboardType(.decimalPad)
                }
                .listRowBackground(Theme.card)

                Section {
                    NavigationLink {
                        portfolioMatrixView
                    } label: {
                        HStack {
                            Text("Choose countries *")
                            Spacer()
                            Text("\(portfolioSelection.count) / \(maxPortfolios)")
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                } header: {
                    Text("Portfolio matrix")
                } footer: {
                    Text("Choose up to \(maxPortfolios) of the 195 UN member countries. Delegates can only register for the portfolios selected here.")
                }
                .listRowBackground(Theme.card)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .navigationTitle("New Committee")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { showCreateConference = false }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Create") { publishConference() }
                        .fontWeight(.semibold)
                        .disabled(!canCreateEvent)
                }
            }
            .fileImporter(isPresented: $showGuideImporter, allowedContentTypes: [.item]) { result in
                if case .success(let url) = result {
                    backgroundGuideName = url.lastPathComponent
                    Haptics.success()
                }
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .dynamicTypeSize(textSizes[textSizeStep])
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    var matrixOptions: [String] {
        let query = matrixSearch.trimmingCharacters(in: .whitespaces)
        let all = CountryDirectory.all
        return query.isEmpty ? all : all.filter { $0.localizedCaseInsensitiveContains(query) }
    }

    func togglePortfolio(_ country: String) {
        if portfolioSelection.contains(country) {
            portfolioSelection.remove(country)
            Haptics.select()
        } else if portfolioSelection.count < maxPortfolios {
            portfolioSelection.insert(country)
            Haptics.select()
        } else {
            Haptics.tap()   // cap reached
        }
    }

    var portfolioMatrixView: some View {
        List {
            Section {
                ForEach(matrixOptions, id: \.self) { country in
                    let chosen = portfolioSelection.contains(country)

                    Button {
                        togglePortfolio(country)
                    } label: {
                        HStack {
                            Text(country)
                                .foregroundStyle(Theme.text)

                            Spacer()

                            Image(systemName: chosen ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(chosen ? Theme.blue : Theme.textSecondary)
                        }
                    }
                    .listRowBackground(Theme.card)
                }
            } header: {
                Text("\(portfolioSelection.count) of \(maxPortfolios) selected")
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.bg)
        .searchable(text: $matrixSearch, prompt: "Search countries")
        .navigationTitle("Portfolio matrix")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Clear") { portfolioSelection.removeAll() }
            }
        }
    }

    func publishConference() {
        var portfolios = Array(portfolioSelection).sorted()
        if portfolios.isEmpty && isTestingModeEnabled {
            portfolios = ["France", "India", "Japan", "United Kingdom", "United States"]
        }

        let event = Conference(
            name: clean(eventName),
            agenda: clean(agenda),
            organisation: clean(organisation),
            backgroundGuide: backgroundGuideName,
            date: eventDate,
            endDate: eventEndDate,
            registrationDeadline: registrationDeadline,
            fee: Double(registrationFee) ?? 0,
            portfolios: portfolios)

        conferences.insert(event, at: 0)
        Haptics.success()
        showCreateConference = false
    }

    func resetEventForm() {
        eventName = ""
        agenda = ""
        organisation = ""
        backgroundGuideName = nil
        registrationFee = ""
        portfolioSelection = []
        matrixSearch = ""
        eventDate = Calendar.current.date(byAdding: .day, value: 30, to: .now) ?? .now
        eventEndDate = Calendar.current.date(byAdding: .day, value: 31, to: .now) ?? .now
        registrationDeadline = Calendar.current.date(byAdding: .day, value: 20, to: .now) ?? .now
    }

    // MARK: - SECRETARY: COMMITTEE DETAILS

    func invitationLabel(_ invitation: EBInvitation) -> String {
        invitation.isExpired ? "Expired" : invitation.status.rawValue
    }

    func invitationColor(_ invitation: EBInvitation) -> Color {
        if invitation.isExpired { return Theme.red }
        switch invitation.status {
        case .accepted: return Theme.green
        case .declined: return Theme.red
        case .pending: return Theme.gold
        }
    }

    var meetingDetailsSheet: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                if let event = selectedConference {
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(event.name).font(.title2.bold())
                            Text(event.organisation)
                                .font(.subheadline)
                                .foregroundStyle(Theme.textSecondary)
                        }

                        sectionCard("COMMITTEE") {
                            Text("Agenda: \(event.agenda)").font(.subheadline)

                            Label(event.date.formatted(date: .long, time: .shortened), systemImage: "calendar")
                            Label("Ends \(event.endDate.formatted(date: .abbreviated, time: .shortened))",
                                  systemImage: "calendar.badge.clock")
                            Label("Registration deadline \(event.registrationDeadline.formatted(date: .abbreviated, time: .omitted))",
                                  systemImage: "hourglass")
                            LabeledContent("Registration fee", value: currency(event.fee))

                            if let guide = event.backgroundGuide {
                                documentRow(guide)
                            }

                            statusPill(event.meetingStatus.rawValue,
                                       color: statusColor(event.meetingStatus))
                        }

                        sectionCard("REGISTRATION LINK") {
                            registrationLinkRow(event)

                            Text("Share this link so delegates can register for \(event.name).")
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)
                        }

                        sectionCard("PORTFOLIO MATRIX · \(event.portfolios.count)") {
                            Text(event.portfolios.joined(separator: ", "))
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)
                        }

                        sectionCard("REGISTRATIONS · \(event.registrations.count)") {
                            if event.registrations.isEmpty {
                                Text("No registrations yet.")
                                    .font(.caption)
                                    .foregroundStyle(Theme.textSecondary)
                            } else {
                                ForEach(event.registrations) { person in
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(person.studentName).font(.subheadline.bold())

                                        Text("\(person.role.rawValue) · \(person.portfolio)")
                                            .font(.caption)
                                            .foregroundStyle(Theme.textSecondary)

                                        Text("Student ID: \(person.studentID)")
                                            .font(.caption2)
                                            .foregroundStyle(Theme.textSecondary)
                                    }
                                }
                            }
                        }

                        sectionCard("EXECUTIVE BOARD INVITES") {
                            MUNInputField("Mail of EB member", text: $inviteEmail, icon: "envelope")
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()

                            Picker("Select role", selection: $invitePosition) {
                                ForEach(EBRole.allCases) { Text($0.rawValue).tag($0.rawValue) }
                            }
                            .pickerStyle(.menu)

                            let validEmail = inviteEmail.contains("@") &&
                                !inviteEmail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

                            actionButton("Send invite", enabled: validEmail || isTestingModeEnabled) {
                                addEBInvitation(to: event.id)
                            }

                            Text("Invitation links expire 48 hours after they are sent.")
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)

                            if event.ebInvitations.isEmpty {
                                Text("No EB invitations sent yet.")
                                    .font(.caption)
                                    .foregroundStyle(Theme.textSecondary)
                            } else {
                                ForEach(event.ebInvitations) { invitation in
                                    VStack(alignment: .leading, spacing: 6) {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(invitation.email).font(.subheadline.bold())
                                                Text(invitation.position)
                                                    .font(.caption)
                                                    .foregroundStyle(Theme.textSecondary)
                                            }

                                            Spacer()

                                            statusPill(invitationLabel(invitation),
                                                       color: invitationColor(invitation))
                                        }

                                        if invitation.status == .declined || invitation.isExpired {
                                            Button("Send invite again") {
                                                resendInvitation(eventID: event.id, invitationID: invitation.id)
                                            }
                                            .font(.caption.bold())
                                        }
                                    }
                                }
                            }
                        }

                        sectionCard("PAYMENTS · SECRETARY ONLY") {
                            LabeledContent("Collected and held", value: currency(event.heldAmount))
                            LabeledContent("Released", value: currency(event.releasedAmount))
                            LabeledContent("Successful payments", value: "\(event.paidCount)")

                            ForEach(event.registrations) { item in
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(item.studentName).font(.subheadline.bold())
                                        Text(item.payment.rawValue)
                                            .font(.caption)
                                            .foregroundStyle(Theme.textSecondary)
                                    }

                                    Spacer()

                                    Text(currency(item.amount))
                                        .font(.subheadline.monospacedDigit())
                                }
                            }

                            Text("Funds are not transferred by this prototype. A compliant payment provider and settlement integration are required.")
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                    .padding(20)
                }
            }
            .background(Theme.bg)
            .navigationTitle("Committee details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { showMeetingDetails = false }
                }
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .dynamicTypeSize(textSizes[textSizeStep])
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}
