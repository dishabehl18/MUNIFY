//
//  ContentView+Dashboards.swift
//  MUNIFY
//
//  Navigation shell for Secretary / EB dashboards and shared dashboard pieces.
//

import SwiftUI

extension ContentView {

    // MARK: - SECRETARY & EB DASHBOARDS

    var roleDashboard: some View {
        NavigationStack {
            Group {
                switch selectedRole {
                case .secretary: secretaryHomeDashboard
                case .eb: ebHomeDashboard
                case .delegate: EmptyView()
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    HStack(spacing: 10) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.25)) { screen = .roleSelect }
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(MunifyTheme.blue)
                        }
                        .accessibilityLabel("Back to role selection")

                        HStack(spacing: 7) {
                            LaurelMark()
                            Text("MUNIFY").font(.headline).tracking(1.5)
                        }
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Switch role", selection: $selectedRole) {
                            ForEach(UserRole.allCases) { role in
                                Text(role.rawValue).tag(role)
                            }
                        }

                        Button("Profile") { showProfile = true }

                        Button("Sign out", role: .destructive) {
                            signOut()
                        }
                    } label: {
                        Image(systemName: "person.crop.circle").font(.title2)
                    }
                }
            }
            .toolbarBackground(MunifyTheme.card, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .foregroundStyle(MunifyTheme.navy)
    }

    func signOut() {
        verification = .notSubmitted
        hasIDPhoto = false
        idPhoto = nil
        activeConferenceID = nil
        screen = .onboarding
    }


    // MARK: Shared dashboard bits

    func pageHeading(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.system(size: 28, weight: .bold, design: .rounded)).foregroundStyle(MunifyTheme.navy)
            Text(subtitle).font(.subheadline).foregroundStyle(MunifyTheme.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    func sectionHeader(_ title: String) -> some View {
        Text(title.uppercased()).font(.caption.bold()).tracking(1.1).foregroundStyle(MunifyTheme.navy2)
    }

    func emptyState(_ title: String, detail: String, icon: String) -> some View {
        MunifyCard {
            VStack(spacing: 10) {
                Image(systemName: icon).font(.system(size: 32)).foregroundStyle(.secondary)
                Text(title).font(.headline)
                Text(detail).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }.frame(maxWidth: .infinity).padding(.vertical, 20)
        }
    }

    func statusColor(_ status: MeetingStatus) -> Color {
        switch status {
        case .live: return Theme.green
        case .paused: return Theme.gold
        case .scheduled: return Theme.blue
        case .ended: return Theme.textSecondary
        }
    }

    func statusPill(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.caption2.bold())
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(color.opacity(0.14))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}
