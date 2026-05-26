//
//  SuggestionsView.swift
//  MoodCloud
//
//  Created by Om Jatinchandra Patel on 5/26/26.
//

import SwiftUI

struct SuggestionsView: View {
    let suggestions: [Suggestion]
    let backendMessage: String?

    @Environment(\.dismiss) private var dismiss
    @State private var completedTools: Set<String> = []
    @State private var helpfulTools: Set<String> = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Suggested for you")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                        Text("Based on how you're feeling right now")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)

                    if let msg = backendMessage {
                        HStack(spacing: 10) {
                            Image(systemName: "wifi.slash")
                                .foregroundStyle(.orange)
                            Text(msg)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .padding(12)
                        .background(Color.orange.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)
                    }

                    if suggestions.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 40))
                                .foregroundStyle(.secondary)
                            Text("No suggestions available")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(32)
                    } else {
                        VStack(spacing: 14) {
                            ForEach(Array(suggestions.enumerated()), id: \.element.id) { i, s in
                                SuggestionCard(
                                    suggestion: s,
                                    rank: i + 1,
                                    isCompleted: completedTools.contains(s.name),
                                    isHelpful: helpfulTools.contains(s.name),
                                    onCompleted: { completedTools.insert(s.name) },
                                    onHelpful: { helpfulTools.insert(s.name) }
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 40)
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.headline)
                }
            }
        }
    }
}

struct SuggestionCard: View {
    let suggestion: Suggestion
    let rank: Int
    let isCompleted: Bool
    let isHelpful: Bool
    let onCompleted: () -> Void
    let onHelpful: () -> Void

    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Main row
            HStack(spacing: 14) {
                // Rank badge
                ZStack {
                    Circle()
                        .fill(rank == 1
                              ? LinearGradient(colors: [.blue, .purple],
                                               startPoint: .topLeading, endPoint: .bottomTrailing)
                              : LinearGradient(colors: [Color(.systemFill), Color(.systemFill)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 36, height: 36)
                    Text("\(rank)")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(rank == 1 ? .white : .secondary)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(suggestion.label)
                        .font(.subheadline.weight(.semibold))
                    Text(suggestion.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(isExpanded ? nil : 1)
                }

                Spacer()

                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.spring(response: 0.3)) { isExpanded.toggle() }
            }

            // Expanded actions
            if isExpanded {
                Divider().padding(.horizontal)

                VStack(spacing: 12) {
                    NavigationLink(destination: ToolGuideView(suggestion: suggestion)) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("Start guided session")
                                .font(.subheadline.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            LinearGradient(colors: [.blue, .purple],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    HStack(spacing: 10) {
                        FeedbackButton(
                            label: isCompleted ? "Completed ✓" : "Mark complete",
                            icon: "checkmark.circle.fill",
                            color: .green,
                            isActive: isCompleted,
                            action: onCompleted
                        )
                        FeedbackButton(
                            label: isHelpful ? "Helpful ✓" : "Was helpful",
                            icon: "hand.thumbsup.fill",
                            color: .blue,
                            isActive: isHelpful,
                            action: onHelpful
                        )
                    }
                }
                .padding(16)
            }
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
    }
}

struct FeedbackButton: View {
    let label: String
    let icon: String
    let color: Color
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                Text(label)
                    .font(.caption.weight(.medium))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isActive ? color.opacity(0.15) : Color(.tertiarySystemGroupedBackground))
            .foregroundStyle(isActive ? color : .secondary)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .disabled(isActive)
    }
}
