//
//  MoodLogView.swift
//  MoodCloud
//
//  Created by Om Jatinchandra Patel on 5/26/26.
//


import SwiftUI
import SwiftData

struct MoodLogView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    enum Stage: Int, CaseIterable {
        case mood, stress, energy, note, submit
        var title: String {
            switch self {
            case .mood:   return "How are you feeling?"
            case .stress: return "Stress level"
            case .energy: return "Energy level"
            case .note:   return "Any notes?"
            case .submit: return "Ready to log"
            }
        }
    }

    @State private var stage: Stage = .mood
    @State private var selectedMood = ""
    @State private var customMood = ""
    @State private var note = ""
    @State private var stressLevel: Double = 3
    @State private var energyLevel: Double = 3
    @State private var isSaving = false
    @State private var showSuggestions = false
    @State private var suggestions: [Suggestion] = []
    @State private var backendMessage: String?

    private let moods: [(String, String)] = [
        ("😰", "stressed"), ("😟", "anxious"), ("😴", "tired"), ("😩", "overwhelmed"),
        ("😌", "calm"),     ("⚡️", "motivated"),("😔", "sad"),   ("😐", "distracted"),
        ("😶", "low"),      ("😊", "happy"),    ("😡", "angry"), ("😐", "okay")
    ]

    var finalMood: String {
        let trimmed = customMood.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? selectedMood : trimmed
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress bar
                ProgressBar(current: stage.rawValue + 1, total: Stage.allCases.count)
                    .padding(.horizontal)
                    .padding(.top, 8)

                // Stage header
                VStack(spacing: 4) {
                    Text(stage.title)
                        .font(.system(size: 22, weight: .medium))
                        .multilineTextAlignment(.center)
                    Text("Step \(stage.rawValue + 1) of \(Stage.allCases.count)")
                        .font(.caption.weight(.regular))
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 20)

                // Content
                ScrollView {
                    contentForStage
                        .padding(.horizontal)
                }

                Spacer(minLength: 0)

                // Navigation buttons
                navButtons
                    .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle("New Check-in")
            .sheet(isPresented: $showSuggestions) {
                SuggestionsView(suggestions: suggestions, backendMessage: backendMessage)
            }
        }
    }

    // MARK: - Stage Content

    @ViewBuilder
    private var contentForStage: some View {
        switch stage {
        case .mood:
            moodGrid

        case .stress:
            LevelSliderSection(
                value: $stressLevel,
                title: "Stress",
                lowLabel: "Very relaxed",
                highLabel: "Very stressed",
                color: stressColor(Int(stressLevel))
            )

        case .energy:
            LevelSliderSection(
                value: $energyLevel,
                title: "Energy",
                lowLabel: "Drained",
                highLabel: "Energised",
                color: energyColor(Int(energyLevel))
            )

        case .note:
            NoteSection(note: $note)

        case .submit:
            ReviewSection(
                mood: finalMood,
                stress: Int(stressLevel),
                energy: Int(energyLevel),
                note: note
            )
        }
    }

    private var moodGrid: some View {
        VStack(spacing: 16) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()),
                                GridItem(.flexible())], spacing: 12) {
                ForEach(moods, id: \.1) { emoji, name in
                    MoodButton(
                        emoji: emoji,
                        title: name.capitalized,
                        isSelected: selectedMood == name
                    ) {
                        selectedMood = name
                        customMood = ""
                    }
                }
            }

            Divider().padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 8) {
                Label("Something else?", systemImage: "pencil")
                    .font(.subheadline.weight(.regular))
                    .foregroundStyle(.secondary)

                TextField("Type your mood…", text: $customMood)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: customMood) {
                        if !customMood.isEmpty { selectedMood = "" }
                    }
            }
        }
        .padding(.bottom, 20)
    }

    // MARK: - Navigation buttons

    private var navButtons: some View {
        HStack(spacing: 12) {
            if stage != .mood {
                Button(action: goBack) {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                    .font(.subheadline.weight(.regular))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(isSaving)
            }

            Button(action: {
                if stage == .submit {
                    Task { await saveMood() }
                } else {
                    goNext()
                }
            }) {
                HStack(spacing: 6) {
                    if isSaving {
                        ProgressView().tint(.white)
                    } else {
                        Text(stage == .submit ? "Save Check-in" : "Continue")
                            .font(.subheadline.weight(.medium))
                        if stage != .submit {
                            Image(systemName: "chevron.right")
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    canContinue
                    ? LinearGradient(colors: [.blue, .purple],
                                     startPoint: .leading, endPoint: .trailing)
                    : LinearGradient(colors: [Color(.systemFill), Color(.systemFill)],
                                     startPoint: .leading, endPoint: .trailing)
                )
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: canContinue ? .blue.opacity(0.3) : .clear, radius: 6, y: 3)
            }
            .disabled(!canContinue || isSaving)
        }
    }

    // MARK: - Helpers

    private var canContinue: Bool {
        stage == .mood ? !finalMood.isEmpty : true
    }

    private func goNext() {
        withAnimation(.spring(response: 0.3)) {
            stage = Stage(rawValue: stage.rawValue + 1) ?? stage
        }
    }

    private func goBack() {
        withAnimation(.spring(response: 0.3)) {
            stage = Stage(rawValue: stage.rawValue - 1) ?? stage
        }
    }

    private func saveMood() async {
        isSaving = true
        let entry = MoodEntry(
            mood: finalMood,
            stressLevel: Int(stressLevel),
            energyLevel: Int(energyLevel),
            note: note
        )
        modelContext.insert(entry)

        do {
            let response = try await MoodCloudAPI.shared.submitCheckIn(
                mood: finalMood,
                stressLevel: Int(stressLevel),
                energyLevel: Int(energyLevel),
                note: note.isEmpty ? nil : note
            )
            suggestions = response.suggestions
            backendMessage = nil
        } catch {
            suggestions = fallbackSuggestions()
            backendMessage = "Saved locally. Backend unavailable — showing default suggestions."
        }

        resetForm()
        isSaving = false
        showSuggestions = true
    }

    private func resetForm() {
        stage = .mood; selectedMood = ""; customMood = ""
        stressLevel = 3; energyLevel = 3; note = ""
    }

    private func stressColor(_ v: Int) -> Color {
        v >= 4 ? .red : v == 3 ? .orange : .green
    }
    private func energyColor(_ v: Int) -> Color {
        v <= 2 ? .red : v == 3 ? .orange : .green
    }

    private func fallbackSuggestions() -> [Suggestion] {
        if Int(stressLevel) >= 4 {
            return [
                Suggestion(name: "box_breathing", label: "Box Breathing",
                           description: "Inhale, hold, exhale, hold for 4 counts each."),
                Suggestion(name: "grounding_54321", label: "5-4-3-2-1 Grounding",
                           description: "Use your senses to ground yourself in the present.")
            ]
        }
        if Int(energyLevel) <= 2 {
            return [
                Suggestion(name: "stretch_reset", label: "Stretch Reset",
                           description: "Do light stretches for 2 minutes."),
                Suggestion(name: "hydration_break", label: "Hydration Break",
                           description: "Drink water and sit still for a minute.")
            ]
        }
        return [
            Suggestion(name: "journal_prompt", label: "Journal Prompt",
                       description: "Write one sentence about what you are feeling and why.")
        ]
    }
}

// MARK: - Helper sub-views

struct ProgressBar: View {
    let current: Int
    let total: Int

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(.systemFill))
                    .frame(height: 6)
                RoundedRectangle(cornerRadius: 4)
                    .fill(LinearGradient(colors: [.blue, .purple],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: geo.size.width * CGFloat(current) / CGFloat(total),
                           height: 6)
                    .animation(.spring(response: 0.4), value: current)
            }
        }
        .frame(height: 6)
    }
}

struct LevelSliderSection: View {
    @Binding var value: Double
    let title: String
    let lowLabel: String
    let highLabel: String
    let color: Color

    var body: some View {
        VStack(spacing: 24) {
            // Big number display
            ZStack {
                Circle()
                    .fill(color.opacity(0.12))
                    .frame(width: 120, height: 120)
                VStack(spacing: 2) {
                    Text("\(Int(value))")
                        .font(.system(size: 52, weight: .thin))
                        .foregroundStyle(color)
                    Text("/ 5")
                        .font(.subheadline.weight(.light))
                        .foregroundStyle(.secondary)
                }
            }
            .animation(.spring(response: 0.3), value: value)
            .padding(.top, 8)

            // Slider
            VStack(spacing: 8) {
                Slider(value: $value, in: 1...5, step: 1)
                    .tint(color)

                HStack {
                    Text(lowLabel)
                    Spacer()
                    Text(highLabel)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal)

            // Dot indicators
            HStack(spacing: 12) {
                ForEach(1...5, id: \.self) { i in
                    Circle()
                        .fill(i <= Int(value) ? color : Color(.systemFill))
                        .frame(width: 12, height: 12)
                        .animation(.spring(response: 0.2), value: value)
                }
            }
        }
        .padding(.vertical, 16)
    }
}

struct NoteSection: View {
    @Binding var note: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Optional — write anything on your mind.")
                .font(.subheadline.weight(.regular))
                .foregroundStyle(.secondary)

            TextEditor(text: $note)
                .frame(minHeight: 160)
                .padding(12)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(.separator), lineWidth: 0.5)
                )

            Text("\(note.count) characters")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.bottom, 20)
    }
}

struct ReviewSection: View {
    let mood: String
    let stress: Int
    let energy: Int
    let note: String

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ReviewRow(icon: "face.smiling.fill", color: MoodMeta.color(for: mood),
                      label: "Mood", value: mood.capitalized + " " + MoodMeta.emoji(for: mood))
            ReviewRow(icon: "bolt.fill", color: stress >= 4 ? .red : stress == 3 ? .orange : .green,
                      label: "Stress", value: "\(stress) / 5")
            ReviewRow(icon: "battery.75percent", color: energy <= 2 ? .red : energy == 3 ? .orange : .green,
                      label: "Energy", value: "\(energy) / 5")
            if !note.isEmpty {
                ReviewRow(icon: "note.text", color: .purple,
                          label: "Note", value: note)
            }
        }
        .padding(.bottom, 20)
    }
}

struct ReviewRow: View {
    let icon: String
    let color: Color
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption.weight(.regular))
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.body.weight(.regular))
                    .lineLimit(2)
            }
            Spacer()
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
