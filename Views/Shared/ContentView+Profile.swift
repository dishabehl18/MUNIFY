//
//  ContentView+Profile.swift
//  MUNIFY
//
//  Profile and settings sheet.
//

import SwiftUI

extension ContentView {

    // MARK: - PROFILE SHEET

    var profileSheet: some View {
        NavigationStack {
            List {
                Section {
                    MUNProfileCard(
                        name: name.isEmpty ? "Delegate" : name,
                        subtitle: email.isEmpty ? "Email not added" : email,
                        initial: userInitial.isEmpty ? "A" : userInitial)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }

                Section("Account") {
                    Label {
                        LabeledContent("Name", value: name.isEmpty ? "—" : name)
                    } icon: {
                        Image(systemName: "person.fill").foregroundStyle(Theme.blue)
                    }

                    Label {
                        LabeledContent("Email", value: email.isEmpty ? "—" : email)
                    } icon: {
                        Image(systemName: "envelope.fill").foregroundStyle(Theme.blue)
                    }

                    Label {
                        LabeledContent("Student ID", value: studentID.isEmpty ? "—" : studentID)
                    } icon: {
                        Image(systemName: "number").foregroundStyle(Theme.blue)
                    }

                    Label {
                        LabeledContent("College", value: college.isEmpty ? "—" : college)
                    } icon: {
                        Image(systemName: "building.columns.fill").foregroundStyle(Theme.blue)
                    }

                    Label {
                        LabeledContent("Verification", value: verification.rawValue)
                    } icon: {
                        Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.green)
                    }
                }
                .listRowBackground(Theme.card)

                Section("Role") {
                    Label {
                        LabeledContent("Current role", value: roleLabel)
                    } icon: {
                        Image(systemName: roleIcon(selectedRole)).foregroundStyle(Theme.blue)
                    }

                    Button {
                        showProfile = false
                        screen = .roleSelect
                    } label: {
                        Label("Switch role", systemImage: "arrow.triangle.2.circlepath")
                    }
                }
                .listRowBackground(Theme.card)

                Section("Uploaded Documents") {
                    documentsList
                }
                .listRowBackground(Theme.card)

                Section("Settings") {
                    Toggle(isOn: $isDarkMode) {
                        Label {
                            Text("Dark mode")
                        } icon: {
                            Image(systemName: isDarkMode ? "moon.fill" : "sun.max.fill")
                                .foregroundStyle(Theme.navy2)
                        }
                    }
                    .tint(Theme.blue)

                    VStack(alignment: .leading, spacing: 10) {
                        Label {
                            Text("Font size")
                        } icon: {
                            Image(systemName: "textformat.size")
                                .foregroundStyle(Theme.blue)
                        }

                        HStack {
                            Text("A").font(.caption)

                            Slider(
                                value: Binding(
                                    get: { Double(textSizeStep) },
                                    set: { textSizeStep = Int($0) }
                                ),
                                in: 0...4,
                                step: 1
                            )
                            .tint(Theme.blue)

                            Text("A").font(.title3)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .listRowBackground(Theme.card)

                #if DEBUG
                Section("Developer testing") {
                    Toggle(isOn: $testingModeEnabled) {
                        Label("Testing mode", systemImage: "hammer.fill")
                    }
                    .tint(Theme.blue)

                    Text("When enabled, workflow prerequisites can be bypassed in this debug build. Original validation checks remain in place when testing mode is off.")
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                }
                .listRowBackground(Theme.card)
                #endif

                Section {
                    Button(role: .destructive) {
                        showProfile = false
                        signOut()
                    } label: {
                        HStack {
                            Spacer()
                            Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                }
                .listRowBackground(Theme.red.opacity(0.14))
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { showProfile = false }
                        .fontWeight(.semibold)
                }
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .dynamicTypeSize(textSizes[textSizeStep])
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}
