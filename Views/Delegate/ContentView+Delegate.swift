//
//  ContentView+Delegate.swift
//  MUNIFY
//
//  Delegate dashboard: discover, view committee, register, review & pay.
//

import SwiftUI

extension ContentView {

    // MARK: - DELEGATE DASHBOARD: DISCOVER

    var homeTab: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: Spacing.l) {
                HStack {
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) { screen = .roleSelect }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Theme.navy2)
                            .frame(width: 36, height: 36)
                            .background(Theme.surfaceAlt)
                            .clipShape(Circle())
                    }
                    .buttonStyle(PressableStyle())
                    .accessibilityLabel("Back to role selection")

                    HStack(spacing: 10) {
                        LaurelLogo(size: 30, tint: Theme.gold)

                        Text("MUNIFY")
                            .font(.system(size: 20, weight: .bold))
                            .tracking(2)
                            .foregroundStyle(Theme.text)
                    }

                    Spacer()

                    Button {
                        showProfile = true
                    } label: {
                        Text(userInitial.isEmpty ? "A" : userInitial)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Theme.text)
                            .frame(width: 42, height: 42)
                            .background(Theme.surfaceAlt)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Theme.gold, lineWidth: 1.5))
                    }
                    .buttonStyle(PressableStyle())
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Hello, \(firstName)")
                        .font(.system(.title, weight: .bold))
                        .foregroundStyle(Theme.text)

                    Text("Delegate · Your conference. Your voice.")
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .padding(.horizontal, Spacing.xl)
            .padding(.top, Spacing.s)
            .padding(.bottom, Spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                Theme.card
                    .clipShape(UnevenRoundedRectangle(
                        bottomLeadingRadius: 26, bottomTrailingRadius: 26))
                    .ignoresSafeArea(edges: .top)
            )

            ScrollView(showsIndicators: false) {
                delegateDiscoverSection
                    .padding(.horizontal, Spacing.xl)
                    .padding(.vertical, Spacing.xl)
            }
        }
    }

    func listHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(.munSection)
                .foregroundStyle(Theme.text)

            Spacer()
        }
    }

    var discoverResults: [Conference] {
        let query = discoverSearch.trimmingCharacters(in: .whitespacesAndNewlines)
        let base = conferences.filter {
            query.isEmpty ||
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.organisation.localizedCaseInsensitiveContains(query) ||
            $0.agenda.localizedCaseInsensitiveContains(query)
        }

        switch discoverSort {
        case .recommended:
            // Open seats first, then lower fee, then more seats.
            return base.sorted { a, b in
                if (a.seatsLeft > 0) != (b.seatsLeft > 0) { return a.seatsLeft > 0 }
                if a.fee != b.fee { return a.fee < b.fee }
                return a.seatsLeft > b.seatsLeft
            }
        case .fee:
            return base.sorted { $0.fee < $1.fee }
        case .institution:
            return base.sorted { $0.organisation.localizedCaseInsensitiveCompare($1.organisation) == .orderedAscending }
        case .capacity:
            return base.sorted { $0.seatsLeft > $1.seatsLeft }
        }
    }

    var delegateDiscoverSection: some View {
        VStack(spacing: Spacing.m) {
            listHeader("Discover Committees")

            MUNInputField("Search committee, institution or agenda",
                          text: $discoverSearch, icon: "magnifyingglass")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(DiscoverSort.allCases) { sort in
                        let selected = discoverSort == sort

                        Button {
                            discoverSort = sort
                        } label: {
                            Text(sort.rawValue)
                                .font(.footnote.weight(.bold))
                                .foregroundStyle(selected ? .white : Theme.text)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(selected ? Theme.navy : Theme.card)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(PressableStyle())
                    }
                }
            }

            if discoverResults.isEmpty {
                MUNEmptyState(
                    icon: "globe",
                    title: conferences.isEmpty ? "No committees listed" : "No matches",
                    message: conferences.isEmpty
                        ? "Committees created by secretariats will appear here."
                        : "Try a different search or sort option.")
            } else {
                ForEach(discoverResults) { discoverCard($0) }
            }
        }
    }

    func myRegistration(in event: Conference) -> Registration? {
        event.registrations.first {
            $0.studentID == studentID && $0.studentName == name
        }
    }

    func registrationOpen(_ event: Conference) -> Bool {
        isTestingModeEnabled || (event.registrationDeadline >= Date() && event.seatsLeft > 0)
    }

    func discoverCard(_ event: Conference) -> some View {
        let registration = myRegistration(in: event)

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(event.name).font(.headline)
                Spacer()
                statusPill(event.meetingStatus.rawValue, color: statusColor(event.meetingStatus))
            }

            Text(event.organisation)
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)

            Text(event.agenda)
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(2)

            Label(event.date.formatted(date: .long, time: .shortened), systemImage: "calendar")
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)

            HStack {
                Label("\(event.seatsLeft) of \(event.capacity) seats", systemImage: "person.2.fill")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
                Spacer()
                Text(currency(event.fee)).font(.headline)
            }

            if let registration {
                Label("Registered as \(registration.portfolio)", systemImage: "checkmark.seal.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.green)

                switch event.meetingStatus {
                case .live:
                    actionButton("Join Committee") {
                        joinRegisteredConference(event, registration)
                    }
                case .paused:
                    Label("Session paused", systemImage: "pause.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(Theme.gold)
                case .scheduled:
                    Text("The committee hasn't started yet. You can join once the Chairperson starts it.")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                case .ended:
                    Label("Session ended", systemImage: "checkmark.seal.fill")
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                }
            } else if !registrationOpen(event) {
                Label("Registration closed", systemImage: "lock.fill")
                    .font(.subheadline)
                    .foregroundStyle(Theme.red)
            } else {
                Text("Register by \(event.registrationDeadline.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }

            Button {
                startFlow(for: event)
            } label: {
                Text("View committee")
                    .font(.subheadline.bold())
                    .foregroundStyle(Theme.blue)
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .background(Theme.blue.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(PressableStyle())
        }
        .munCard()
    }

    func startFlow(for event: Conference) {
        viewedConferenceID = event.id
        flowStep = 0
        portfolioSearch = ""
        showCommitteeFlow = true
    }

    // MARK: Delegate flow sheet: view → register → review & pay → done

    var flowTitle: String {
        switch flowStep {
        case 0: return "Committee"
        case 1: return "Registration"
        case 2: return "Review & pay"
        default: return "Registered"
        }
    }

    var committeeFlowSheet: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                if let event = viewedConference {
                    VStack(alignment: .leading, spacing: 16) {
                        switch flowStep {
                        case 0: viewStep(event)
                        case 1: registrationStep(event)
                        case 2: paymentStep(event)
                        default: doneStep(event)
                        }
                    }
                    .padding(20)
                }
            }
            .background(Theme.bg)
            .navigationTitle(flowTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if flowStep == 1 || flowStep == 2 {
                        Button("Back") { flowStep -= 1 }
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button(flowStep == 3 ? "Done" : "Close") { showCommitteeFlow = false }
                }
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .dynamicTypeSize(textSizes[textSizeStep])
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    @ViewBuilder
    func viewStep(_ event: Conference) -> some View {
        pageHeading(event.name, subtitle: event.organisation)

        sectionCard("AGENDA") {
            Text(event.agenda).font(.subheadline)
        }

        sectionCard("DETAILS") {
            Label(event.date.formatted(date: .long, time: .shortened), systemImage: "calendar")
            Label("Ends \(event.endDate.formatted(date: .abbreviated, time: .shortened))", systemImage: "calendar.badge.clock")
            Label("Register by \(event.registrationDeadline.formatted(date: .abbreviated, time: .omitted))", systemImage: "hourglass")
            LabeledContent("Registration fee", value: currency(event.fee))
            LabeledContent("Seats left", value: "\(event.seatsLeft) of \(event.capacity)")

            if let guide = event.backgroundGuide {
                documentRow(guide)
            }
        }

        if let registration = myRegistration(in: event) {
            Label("You're registered as \(registration.portfolio)", systemImage: "checkmark.seal.fill")
                .font(.headline)
                .foregroundStyle(Theme.green)
        } else if !registrationOpen(event) {
            Label("Registration closed", systemImage: "lock.fill")
                .font(.headline)
                .foregroundStyle(Theme.red)
        } else {
            Text("Do you wish to participate?")
                .font(.headline)

            actionButton("Yes, register") { flowStep = 1 }

            Button {
                showCommitteeFlow = false
            } label: {
                Text("No, back to discover")
                    .font(.headline)
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .munSurface(radius: 14)
            }
            .buttonStyle(PressableStyle())
        }
    }

    func takenPortfolios(in event: Conference) -> Set<String> {
        Set(event.registrations.map(\.portfolio))
    }

    func availablePortfolios(in event: Conference) -> [String] {
        let query = portfolioSearch.trimmingCharacters(in: .whitespaces)
        return query.isEmpty
            ? event.portfolios
            : event.portfolios.filter { $0.localizedCaseInsensitiveContains(query) }
    }

    @ViewBuilder
    func registrationStep(_ event: Conference) -> some View {
        pageHeading("Committee registration", subtitle: event.name)

        sectionCard("FEES") {
            LabeledContent("Registration fee", value: currency(event.fee))
        }

        sectionCard("COUNTRY PORTFOLIO") {
            MUNInputField("Search portfolios", text: $portfolioSearch, icon: "magnifyingglass")

            ForEach(availablePortfolios(in: event), id: \.self) { country in
                let taken = takenPortfolios(in: event).contains(country)
                let chosen = portfolioChoices[event.id] == country

                Button {
                    portfolioChoices[event.id] = country
                    Haptics.select()
                } label: {
                    HStack {
                        Text(country)
                            .foregroundStyle(Theme.text)

                        Spacer()

                        if taken {
                            Text("Taken")
                                .font(.caption.bold())
                                .foregroundStyle(Theme.textSecondary)
                        } else if chosen {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Theme.blue)
                        }
                    }
                    .padding(.vertical, 4)
                    .opacity(taken ? 0.45 : 1)
                }
                .disabled(taken)
            }
        }

        actionButton(
            "Continue",
            enabled: isTestingModeEnabled || portfolioChoices[event.id] != nil
        ) {
            flowStep = 2
        }
    }

    @ViewBuilder
    func paymentStep(_ event: Conference) -> some View {
        pageHeading("Your registrations", subtitle: "Review everything before you pay")

        sectionCard("ALL REGISTRATIONS") {
            ForEach(myRegistrations) { item in
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.conferenceName).font(.subheadline.bold())
                        Text("\(item.registration.portfolio) · \(item.registration.payment.rawValue)")
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                    }
                    Spacer()
                    Text(currency(item.registration.amount))
                        .font(.subheadline.monospacedDigit())
                }
            }

            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(event.name).font(.subheadline.bold())
                    Text("\(portfolioChoices[event.id] ?? "—") · Awaiting payment")
                        .font(.caption)
                        .foregroundStyle(Theme.gold)
                }
                Spacer()
                Text(currency(event.fee))
                    .font(.subheadline.monospacedDigit())
            }
        }

        Text("Make payment?")
            .font(.headline)

        actionButton("Yes, pay \(currency(event.fee))", color: Theme.green) {
            completeRegistration(event)
        }

        Button {
            showCommitteeFlow = false
        } label: {
            Text("No, back to discover")
                .font(.headline)
                .foregroundStyle(Theme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .munSurface(radius: 14)
        }
        .buttonStyle(PressableStyle())

        Text("Prototype: payments are recorded locally. A compliant payment provider is not connected yet.")
            .font(.caption)
            .foregroundStyle(Theme.textSecondary)
    }

    @ViewBuilder
    func doneStep(_ event: Conference) -> some View {
        VStack(spacing: 14) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 54))
                .foregroundStyle(Theme.green)

            Text("You're registered")
                .font(.title2.bold())

            Text("Tap Join Committee on \(event.name) once the Chairperson starts the session.")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)

        actionButton("Back to discover") { showCommitteeFlow = false }
    }

    func completeRegistration(_ event: Conference) {
        guard myRegistration(in: event) == nil,
              let index = conferences.firstIndex(where: { $0.id == event.id }) else { return }

        let portfolio = portfolioChoices[event.id] ?? (isTestingModeEnabled ? "Unassigned" : "")
        guard !portfolio.isEmpty else { return }

        let record = Registration(
            studentName: name,
            studentID: studentID,
            role: .delegate,
            portfolio: portfolio,
            amount: event.fee,
            payment: .held)

        conferences[index].registrations.append(record)
        Haptics.success()
        flowStep = 3
    }

    /// Delegate: "Click on Join Committee" → Present / Present & Voting → mic & camera → meeting.
    func joinRegisteredConference(_ event: Conference, _ registration: Registration) {
        committeeName = event.name
        committeeTopic = event.agenda
        selectedCountry = Country.named(registration.portfolio) ?? .custom(registration.portfolio)
        activeConferenceID = event.id
        screen = .preJoin
    }
}
