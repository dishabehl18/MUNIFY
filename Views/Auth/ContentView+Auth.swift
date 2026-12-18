//
//  ContentView+Auth.swift
//  MUNIFY
//
//  Login, student verification and role selection.
//

import SwiftUI
import PhotosUI

extension ContentView {

    // MARK: - LOGIN / ONBOARDING

    var canContinueOnboarding: Bool {
        isTestingModeEnabled || (
            !name.trimmingCharacters(in: .whitespaces).isEmpty && email.contains("@")
        )
    }

    var onboardingView: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            VStack(spacing: Spacing.xl) {
                Spacer()

                LaurelLogo(size: 96, tint: Theme.gold)

                VStack(spacing: 8) {
                    Text("MUNIFY")
                        .font(.system(size: 34, weight: .bold))
                        .tracking(3)
                        .foregroundStyle(Theme.text)

                    Text("Your conference. Your voice.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                }

                Spacer()

                VStack(spacing: Spacing.m) {
                    MUNInputField("Full name", text: $name, icon: "person")

                    MUNInputField("Email address", text: $email, icon: "envelope")
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            screen = (isTestingModeEnabled || verification == .approved) ? .roleSelect : .verification
                        }
                    } label: {
                        MUNButtonLabel("Continue", kind: .accent)
                    }
                    .buttonStyle(PressableStyle())
                    .disabled(!canContinueOnboarding)
                    .opacity(canContinueOnboarding ? 1 : 0.5)

                    Text("Continue with your student details to verify your identity.")
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)

                    #if DEBUG
                    VStack(alignment: .leading, spacing: 6) {
                        Toggle("Enable testing mode", isOn: $testingModeEnabled)
                            .tint(Theme.blue)
                            .foregroundStyle(Theme.text)
                        Text("Debug builds only. Bypasses workflow prerequisites so you can test the remaining screens.")
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                    }
                    .padding(12)
                    .munSurface(radius: 12)
                    #endif
                }

                Spacer().frame(height: Spacing.s)
            }
            .padding(Spacing.xl)
        }
    }

    // MARK: - STUDENT VERIFICATION

    var canSubmitVerification: Bool {
        isTestingModeEnabled || (
            !studentID.trimmingCharacters(in: .whitespaces).isEmpty &&
            !college.trimmingCharacters(in: .whitespaces).isEmpty &&
            hasIDPhoto
        )
    }

    var verificationView: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                backButton { screen = .onboarding }

                Text("Verify your student identity")
                    .font(.largeTitle.bold())

                Text("Your details and college ID card are reviewed manually before you can access MUNIFY.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)

                fieldLabel("STUDENT ID")
                MUNInputField("Student ID / University roll number", text: $studentID, icon: "number")

                fieldLabel("COLLEGE")
                MUNInputField("College / University", text: $college, icon: "building.columns")

                fieldLabel("ID CARD")
                PhotosPicker(selection: $idPhoto, matching: .images) {
                    Label(hasIDPhoto ? "ID card attached" : "Upload college ID card",
                          systemImage: hasIDPhoto ? "checkmark.seal.fill" : "person.text.rectangle")
                        .font(.headline)
                        .foregroundStyle(hasIDPhoto ? Theme.green : Theme.blue)
                        .frame(maxWidth: .infinity)
                        .padding(16)
                        .munSurface(radius: 14)
                }
                .onChange(of: idPhoto) { _, item in
                    guard let item else {
                        hasIDPhoto = false
                        return
                    }
                    Task {
                        let data = try? await item.loadTransferable(type: Data.self)
                        hasIDPhoto = data != nil
                    }
                }

                if verification == .pending {
                    statusPanel(
                        "Verification pending",
                        detail: "Your ID card has been submitted. A reviewer must approve it before access is granted.",
                        color: Theme.gold, icon: "clock.fill")
                } else if verification == .rejected {
                    statusPanel(
                        "Resubmission required",
                        detail: "Please check your details and upload a clear ID card.",
                        color: Theme.red, icon: "exclamationmark.circle.fill")
                }

                actionButton(
                    isTestingModeEnabled ? "Continue in testing mode" : "Submit for manual verification",
                    enabled: canSubmitVerification
                ) {
                    Haptics.success()
                    if isTestingModeEnabled {
                        screen = .roleSelect
                    } else {
                        verification = .pending
                    }
                }

                // Preview-only control. Replace with an authenticated reviewer queue in production.
                DisclosureGroup("Prototype reviewer controls") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("For UI testing only. In production, only an authorised verification reviewer can approve or reject a submitted ID.")
                            .font(.footnote)
                            .foregroundStyle(Theme.textSecondary)

                        Button("Simulate reviewer approval") {
                            verification = .approved
                            Haptics.success()
                            screen = .roleSelect
                        }
                        .foregroundStyle(Theme.green)
                        .disabled(verification != .pending)

                        Button("Simulate rejection") {
                            verification = .rejected
                        }
                        .foregroundStyle(Theme.red)
                        .disabled(verification != .pending)
                    }
                    .padding(.top, 6)
                }
                .padding(14)
                .munSurface(radius: 14)
            }
            .padding(22)
        }
    }

    func statusPanel(_ title: String, detail: String, color: Color, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(color)

            Text(detail)
                .font(.footnote)
                .foregroundStyle(Theme.textSecondary)
        }
        .munCard()
    }

    // MARK: - ROLE SELECTION (Home screen)

    var roleSelectView: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                backButton { screen = .verification }

                HStack(spacing: 10) {
                    LaurelLogo(size: 30, tint: Theme.gold)

                    Text("MUNIFY")
                        .font(.system(size: 20, weight: .bold))
                        .tracking(2)
                }

                Text("Select your role")
                    .font(.largeTitle.bold())

                Text("Choose how you will participate in MUNIFY. You can switch later from your profile.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)

                roleSelector

                actionButton("Continue") {
                    Haptics.tap()
                    withAnimation(.easeInOut(duration: 0.25)) { screen = .dashboard }
                }
            }
            .padding(22)
        }
    }

    func roleIcon(_ role: UserRole) -> String {
        switch role {
        case .delegate: return "flag.fill"
        case .eb: return "star.fill"
        case .secretary: return "doc.text.fill"
        }
    }

    func roleSubtitle(_ role: UserRole) -> String {
        switch role {
        case .delegate: return "Discover committees and represent a country"
        case .eb: return "Chair, vice chair or rapporteur by invitation"
        case .secretary: return "Create committees and manage registrations"
        }
    }

    var roleSelector: some View {
        VStack(spacing: 10) {
            ForEach(UserRole.allCases) { role in
                let selected = selectedRole == role

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { selectedRole = role }
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: roleIcon(role))
                            .font(.title3)
                            .foregroundStyle(selected ? .white : Theme.navy)
                            .frame(width: 42, height: 42)
                            .background(selected ? Theme.navy : Theme.navy.opacity(0.10))
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 2) {
                            Text(role.rawValue)
                                .font(.headline)
                            Text(roleSubtitle(role))
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)
                                .multilineTextAlignment(.leading)
                        }

                        Spacer()

                        Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(selected ? Theme.blue : Theme.textSecondary)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity)
                    .background(Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(selected ? Theme.blue : .clear, lineWidth: 2)
                    }
                }
                .buttonStyle(PressableStyle())
            }
        }
    }
}
