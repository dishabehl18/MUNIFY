//
//  ContentView+Marksheet.swift
//  MUNIFY
//
//  Delegate marksheet (GSL, POI, MOD, Lobbying, Chit) and summary.
//

import SwiftUI

extension ContentView {

    // MARK: - MARKSHEET

    func fmt(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...2)))
    }

    func delegateTitle(_ participant: Participant) -> String {
        participant.country.map { "\($0.flag) \($0.name)" } ?? participant.name
    }

    func loadMarksheet() {
        guard let id = selectedDelegateID else {
            rubricScores = [:]
            remarkText = ""
            awardSelection = "None"
            return
        }

        rubricScores = savedRubrics[id] ?? [:]
        remarkText = savedRemarks[id] ?? ""
        awardSelection = savedAwards[id] ?? "None"
    }

    func rubricRow(_ item: RubricItem) -> some View {
        HStack(spacing: 8) {
            Text(item.title)

            Spacer()

            TextField(
                "0",
                value: Binding(
                    get: { min(rubricScores[item.key] ?? 0, maxFor(item)) },
                    set: { rubricScores[item.key] = min(max($0, 0), maxFor(item)) }
                ),
                format: .number
            )
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.center)
            .monospacedDigit()
            .frame(width: 60)
            .padding(.vertical, 8)
            .background(Theme.blue.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            Text("/")
                .foregroundStyle(Theme.textSecondary)

            TextField(
                "0",
                value: Binding(
                    get: { maxFor(item) },
                    set: { rubricMaxes[item.key] = max($0, 0) }
                ),
                format: .number
            )
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.center)
            .monospacedDigit()
            .frame(width: 60)
            .padding(.vertical, 8)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Theme.textSecondary.opacity(0.3), lineWidth: 1)
            }
        }
        .padding(.vertical, 2)
    }

    var evaluationSheet: some View {
        NavigationStack {
            Form {
                Section("Portfolio") {
                    Picker("Delegate", selection: $selectedDelegateID) {
                        ForEach(delegates) { participant in
                            Text(delegateTitle(participant))
                                .tag(Optional(participant.id))
                        }
                    }
                    .pickerStyle(.menu)
                    .onChange(of: selectedDelegateID) { _, _ in
                        loadMarksheet()
                    }
                }

                Section {
                    Text("Type the score on the left and the maximum marks (out of) on the right for each column.")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }

                ForEach(rubricSections) { section in
                    Section(section.title) {
                        ForEach(section.items) { item in
                            rubricRow(item)
                        }
                    }
                }

                Section("Total") {
                    HStack {
                        Text("TOTAL")
                            .font(.headline)

                        Spacer()

                        Text("\(fmt(totalEvaluationScore)) / \(fmt(rubricMaxTotal))")
                            .font(.title2.bold().monospacedDigit())
                    }
                }

                Section("Award / Rank") {
                    Picker("Award", selection: $awardSelection) {
                        ForEach(awardOptions, id: \.self) { award in
                            Text(award).tag(award)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Summary") {
                    TextEditor(text: $remarkText)
                        .frame(minHeight: 100)
                }

                Button("Save Marksheet") {
                    saveEvaluation()
                }
                .disabled(selectedDelegateID == nil)
            }
            .navigationTitle("Delegate Marksheet")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        showEvaluation = false
                    }
                }
            }
        }
    }
}
