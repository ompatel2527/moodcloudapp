//
//  ToolGuideView.swift
//  MoodCloud
//
//  Created by Om Jatinchandra Patel on 5/26/26.
//

import SwiftUI
import SwiftData
internal import Combine

struct ToolGuideView: View {
    let suggestion: Suggestion

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var currentStep = 0
    @State private var journalResponses: [Int: String] = [:]
    @State private var timerSeconds = 0
    @State private var timerRunning = false
    @State private var timerTotal = 0
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var toolColor: Color {
        switch suggestion.name {
        case "box_breathing", "grounding_54321", "calm_mode": return .blue
        case "two_minute_walk", "stretch_reset": return .green
        case "task_simplify", "focus_sprint": return .orange
        case "brain_dump", "journal_prompt", "journal_reflection": return .purple
        case "gratitude_reflection": return .red
        case "hydration_break", "rest_eyes": return .cyan
        default: return .blue
        }
    }

    var needsTextBox: Bool {
        ["journal_reflection", "journal_prompt", "brain_dump",
         "gratitude_reflection", "task_simplify"].contains(suggestion.name)
    }

    var steps: [GuideStep] {
        switch suggestion.name {
        case "box_breathing":
            return [
                GuideStep("Sit comfortably and relax your shoulders.", timer: nil),
                GuideStep("Breathe in slowly through your nose.", timer: 4, label: "Inhale"),
                GuideStep("Hold your breath gently.", timer: 4, label: "Hold"),
                GuideStep("Exhale slowly through your mouth.", timer: 4, label: "Exhale"),
                GuideStep("Hold again before the next breath.", timer: 4, label: "Hold"),
                GuideStep("Repeat this cycle 3 more times on your own.", timer: nil),
            ]
        case "grounding_54321", "grounding":
            return [
                GuideStep("Find a comfortable position and take a slow breath.", timer: nil),
                GuideStep("Name 5 things you can see right now.", timer: 30, label: "Look around"),
                GuideStep("Name 4 things you can physically feel.", timer: 30, label: "Feel"),
                GuideStep("Name 3 things you can hear.", timer: 30, label: "Listen"),
                GuideStep("Name 2 things you can smell.", timer: 20, label: "Smell"),
                GuideStep("Name 1 thing you can taste.", timer: 10, label: "Taste"),
                GuideStep("Take one slow breath. Notice how you feel.", timer: nil),
            ]
        case "two_minute_walk":
            return [
                GuideStep("Stand up and loosen your shoulders.", timer: nil),
                GuideStep("Walk slowly — no destination needed.", timer: 120, label: "Walk"),
                GuideStep("Breathe naturally as you move.", timer: nil),
                GuideStep("Notice how your body feels right now.", timer: nil),
            ]
        case "task_simplify":
            return [
                GuideStep("Write down what's overwhelming you.", timer: nil),
                GuideStep("Cross off anything that can wait until tomorrow.", timer: nil),
                GuideStep("Circle only your top 3 most important tasks.", timer: nil),
                GuideStep("Set a 5-minute timer and start the first one.", timer: nil),
                GuideStep("Commit to starting — not finishing.", timer: nil),
            ]
        case "brain_dump":
            return [
                GuideStep("Write everything that is on your mind right now.", timer: 120, label: "Write freely"),
                GuideStep("Don't organise — just keep going until the timer ends.", timer: nil),
                GuideStep("Circle the one thing that feels most urgent.", timer: nil),
                GuideStep("Write one next step for that single thing.", timer: nil),
                GuideStep("Let the rest wait for now.", timer: nil),
            ]
        case "hydration_break":
            return [
                GuideStep("Drink a full glass of water.", timer: nil),
                GuideStep("Sit still and relax your jaw.", timer: 30, label: "Rest"),
                GuideStep("Drop and roll your shoulders.", timer: nil),
                GuideStep("Take 3 slow, deep breaths.", timer: nil),
                GuideStep("Notice whether your body feels any calmer.", timer: nil),
            ]
        case "stretch_reset":
            return [
                GuideStep("Roll your shoulders slowly forward, then back.", timer: 20, label: "Shoulders"),
                GuideStep("Gently tilt your neck left, then right.", timer: 20, label: "Neck"),
                GuideStep("Open and slowly close your hands 5 times.", timer: 15, label: "Hands"),
                GuideStep("Stand and stretch your back upward.", timer: 20, label: "Back"),
                GuideStep("Take one slow breath and check in with yourself.", timer: nil),
            ]
        case "journal_prompt", "journal_reflection":
            return [
                GuideStep("What triggered this mood today?", timer: nil),
                GuideStep("What are you feeling in your body right now?", timer: nil),
                GuideStep("What do you actually need in this moment?", timer: nil),
                GuideStep("What is one small action you can take in the next 10 minutes?", timer: nil),
                GuideStep("Write one kind sentence to yourself.", timer: nil),
            ]
        case "gratitude_reflection":
            return [
                GuideStep("Write one thing you are grateful for right now.", timer: nil),
                GuideStep("Write one person or place that makes you feel grounded.", timer: nil),
                GuideStep("Write one thing you handled better than you think.", timer: nil),
                GuideStep("Write one small thing you can look forward to.", timer: nil),
                GuideStep("End with one kind sentence to yourself.", timer: nil),
            ]
        case "calm_mode":
            return [
                GuideStep("Lower your shoulders away from your ears.", timer: nil),
                GuideStep("Unclench your jaw and soften your face.", timer: nil),
                GuideStep("Slow your breathing down gradually.", timer: 60, label: "Breathe"),
                GuideStep("Reduce any noise or brightness around you.", timer: nil),
                GuideStep("Give yourself permission to fully pause.", timer: nil),
            ]
        case "focus_sprint":
            return [
                GuideStep("Pick one task — the smallest possible action.", timer: nil),
                GuideStep("Close all other tabs and distractions.", timer: nil),
                GuideStep("Work on just that one thing.", timer: 300, label: "Sprint"),
                GuideStep("When the timer ends, pause and acknowledge your effort.", timer: nil),
            ]
        case "rest_eyes":
            return [
                GuideStep("Look away from all screens.", timer: nil),
                GuideStep("Focus on something at least 6 metres away.", timer: 20, label: "20-20-20"),
                GuideStep("Close your eyes and cup your palms over them.", timer: 30, label: "Rest"),
                GuideStep("Slowly blink a few times to re-lubricate your eyes.", timer: nil),
            ]
        default:
            return [
                GuideStep(suggestion.description, timer: nil),
                GuideStep("Take one slow breath.", timer: nil),
                GuideStep("Try this for 1–2 minutes.", timer: nil),
                GuideStep("Notice whether you feel even slightly different.", timer: nil),
            ]
        }
    }

    var currentStepData: GuideStep { steps[currentStep] }
    var progress: Double { Double(currentStep + 1) / Double(steps.count) }

    var body: some View {
        VStack(spacing: 0) {
            // Progress + step count
            VStack(spacing: 6) {
                ProgressBar(current: currentStep + 1, total: steps.count)
                    .padding(.horizontal)
                HStack {
                    Text(suggestion.label)
                        .font(.headline)
                    Spacer()
                    Text("Step \(currentStep + 1) of \(steps.count)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal)
            }
            .padding(.vertical, 16)

            ScrollView {
                VStack(spacing: 24) {
                    // Step card
                    VStack(spacing: 16) {
                        if let label = currentStepData.timerLabel {
                            Text(label)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(toolColor)
                                .textCase(.uppercase)
                                .tracking(1.5)
                        }

                        Text(currentStepData.text)
                            .font(.system(size: 22, weight: .medium, design: .rounded))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                    }
                    .padding(28)
                    .frame(maxWidth: .infinity, minHeight: 160)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(toolColor.opacity(0.08))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(toolColor.opacity(0.15), lineWidth: 1)
                    )
                    .padding(.horizontal)

                    // Timer section
                    if let total = currentStepData.timerSeconds {
                        TimerSection(
                            secondsLeft: timerSeconds,
                            totalSeconds: total,
                            isRunning: timerRunning,
                            color: toolColor,
                            onToggle: {
                                if !timerRunning && timerSeconds == 0 {
                                    timerSeconds = total
                                    timerTotal = total
                                }
                                timerRunning.toggle()
                            },
                            onReset: {
                                timerRunning = false
                                timerSeconds = total
                                timerTotal = total
                            }
                        )
                        .padding(.horizontal)
                    }

                    // Text input for reflection tools
                    if needsTextBox {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Your response")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            TextEditor(
                                text: Binding(
                                    get: { journalResponses[currentStep] ?? "" },
                                    set: { journalResponses[currentStep] = $0 }
                                )
                            )
                            .frame(minHeight: 140)
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color(.separator), lineWidth: 0.5)
                            )
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 120)
            }

            // Bottom nav
            VStack(spacing: 0) {
                Divider()
                HStack(spacing: 12) {
                    if currentStep > 0 {
                        Button(action: prevStep) {
                            HStack(spacing: 6) {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .font(.headline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }

                    Button(action: nextStep) {
                        Text(currentStep == steps.count - 1 ? "Done 🎉" : "Next")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(colors: [toolColor, toolColor.opacity(0.7)],
                                               startPoint: .leading, endPoint: .trailing)
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(color: toolColor.opacity(0.3), radius: 6, y: 3)
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
                .background(Color(.systemGroupedBackground))
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .onReceive(timer) { _ in
            guard timerRunning, timerSeconds > 0 else {
                if timerSeconds == 0 { timerRunning = false }
                return
            }
            timerSeconds -= 1
        }
    }

    private func nextStep() {
        timerRunning = false
        timerSeconds = 0
        if currentStep < steps.count - 1 {
            withAnimation(.spring(response: 0.3)) { currentStep += 1 }
            if let t = steps[currentStep].timerSeconds {
                timerSeconds = t; timerTotal = t
            }
        } else {
            saveReflectionIfNeeded()
            dismiss()
        }
    }

    private func prevStep() {
        timerRunning = false
        timerSeconds = 0
        if currentStep > 0 {
            withAnimation(.spring(response: 0.3)) { currentStep -= 1 }
            if let t = steps[currentStep].timerSeconds {
                timerSeconds = t; timerTotal = t
            }
        }
    }

    private func saveReflectionIfNeeded() {
        guard needsTextBox else { return }
        let combined = steps.enumerated().compactMap { i, step -> String? in
            let resp = (journalResponses[i] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !resp.isEmpty else { return nil }
            return "Q: \(step.text)\nA: \(resp)"
        }.joined(separator: "\n\n")
        guard !combined.isEmpty else { return }
        modelContext.insert(GuidedReflection(
            suggestionName: suggestion.name,
            suggestionLabel: suggestion.label,
            responses: combined
        ))
    }
}

struct GuideStep {
    let text: String
    let timerSeconds: Int?
    let timerLabel: String?
    init(_ text: String, timer: Int? = nil, label: String? = nil) {
        self.text = text
        self.timerSeconds = timer
        self.timerLabel = label
    }
}

struct TimerSection: View {
    let secondsLeft: Int
    let totalSeconds: Int
    let isRunning: Bool
    let color: Color
    let onToggle: () -> Void
    let onReset: () -> Void

    private var progress: Double {
        totalSeconds > 0 ? 1.0 - Double(secondsLeft) / Double(totalSeconds) : 0
    }

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.12), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(color, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: progress)

                VStack(spacing: 2) {
                    Text(timeString(secondsLeft))
                        .font(.system(size: 36, weight: .bold, design: .monospaced))
                        .foregroundStyle(color)
                    if totalSeconds > 0 {
                        Text("of \(timeString(totalSeconds))")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(width: 130, height: 130)

            HStack(spacing: 12) {
                Button(action: onToggle) {
                    HStack(spacing: 6) {
                        Image(systemName: isRunning ? "pause.fill" : "play.fill")
                        Text(isRunning ? "Pause" : (secondsLeft == totalSeconds ? "Start" : "Resume"))
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(color)
                    .clipShape(Capsule())
                }

                Button(action: onReset) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(color)
                        .padding(12)
                        .background(color.opacity(0.12))
                        .clipShape(Circle())
                }
            }
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func timeString(_ s: Int) -> String {
        let m = s / 60, sec = s % 60
        return m > 0 ? String(format: "%d:%02d", m, sec) : "\(s)s"
    }
}
