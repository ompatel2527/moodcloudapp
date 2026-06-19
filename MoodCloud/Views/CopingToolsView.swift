//
//  CopingToolsView.swift
//  MoodCloud
//
//  Created by Om Jatinchandra Patel on 5/26/26.
//
//
//  CopingToolsView.swift
//  MoodCloud
//

import SwiftUI

struct CopingTool: Identifiable {
    let id = UUID()
    let name: String
    let title: String
    let icon: String
    let description: String
    let category: String
    let durationLabel: String
    let color: Color
}

struct CopingToolsView: View {
    @State private var selectedCategory: String? = nil

    let tools: [CopingTool] = [
        CopingTool(name: "box_breathing",
                   title: "Box Breathing",
                   icon: "wind",
                   description: "Inhale for 4 seconds, hold for 4, exhale for 4, hold again for 4.",
                   category: "Calm",
                   durationLabel: "2 min",
                   color: .blue),
        CopingTool(name: "grounding_54321",
                   title: "5-4-3-2-1 Grounding",
                   icon: "hand.raised.fill",
                   description: "Use all five senses to anchor yourself in the present moment.",
                   category: "Calm",
                   durationLabel: "3 min",
                   color: .teal),
        CopingTool(name: "calm_mode",
                   title: "Calm Mode",
                   icon: "moon.stars.fill",
                   description: "A guided breathing and grounding session for overwhelm.",
                   category: "Calm",
                   durationLabel: "5 min",
                   color: .indigo),
        CopingTool(name: "two_minute_walk",
                   title: "2-Minute Walk",
                   icon: "figure.walk",
                   description: "Step away and reset with brief movement.",
                   category: "Move",
                   durationLabel: "2 min",
                   color: .green),
        CopingTool(name: "stretch_reset",
                   title: "Stretch Reset",
                   icon: "figure.flexibility",
                   description: "Do light stretches to release tension in your body.",
                   category: "Move",
                   durationLabel: "2 min",
                   color: .mint),
        CopingTool(name: "task_simplify",
                   title: "Reduce to Top 3",
                   icon: "list.number",
                   description: "Cut your task list down to the 3 most important items.",
                   category: "Focus",
                   durationLabel: "5 min",
                   color: .orange),
        CopingTool(name: "focus_sprint",
                   title: "5-Min Focus Sprint",
                   icon: "timer",
                   description: "Pick one tiny task and work on it for just 5 minutes.",
                   category: "Focus",
                   durationLabel: "5 min",
                   color: .yellow),
        CopingTool(name: "brain_dump",
                   title: "Brain Dump",
                   icon: "brain",
                   description: "Write everything on your mind for 2 minutes, unfiltered.",
                   category: "Reflect",
                   durationLabel: "2 min",
                   color: .purple),
        CopingTool(name: "journal_prompt",
                   title: "Journal Prompt",
                   icon: "pencil.and.scribble",
                   description: "Write one sentence about what you're feeling and why.",
                   category: "Reflect",
                   durationLabel: "5 min",
                   color: .pink),
        CopingTool(name: "gratitude_reflection",
                   title: "Gratitude Reflection",
                   icon: "heart.fill",
                   description: "List 3 things that are okay right now.",
                   category: "Reflect",
                   durationLabel: "3 min",
                   color: .red),
        CopingTool(name: "hydration_break",
                   title: "Hydration Break",
                   icon: "drop.fill",
                   description: "Drink water and sit still for a calming minute.",
                   category: "Reset",
                   durationLabel: "1 min",
                   color: .cyan),
        CopingTool(name: "rest_eyes",
                   title: "Rest Your Eyes",
                   icon: "eye.slash.fill",
                   description: "Look away from screens and relax your eyes for 60 seconds.",
                   category: "Reset",
                   durationLabel: "1 min",
                   color: .gray),
    ]

    private let categories = ["Calm", "Move", "Focus", "Reflect", "Reset"]

    private var filteredTools: [CopingTool] {
        guard let cat = selectedCategory else { return tools }
        return tools.filter { $0.category == cat }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Category filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            CategoryChip(label: "All", icon: "square.grid.2x2.fill",
                                         isSelected: selectedCategory == nil) {
                                selectedCategory = nil
                            }
                            ForEach(categories, id: \.self) { cat in
                                CategoryChip(label: cat, icon: iconFor(cat),
                                             isSelected: selectedCategory == cat) {
                                    selectedCategory = selectedCategory == cat ? nil : cat
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 4)
                    }

                    // Tools grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())],
                              spacing: 14) {
                        ForEach(filteredTools) { tool in
                            NavigationLink(destination: ToolGuideView(
                                suggestion: Suggestion(
                                    name: tool.name,
                                    label: tool.title,
                                    description: tool.description
                                )
                            )) {
                                ToolCard(tool: tool)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 32)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Coping Tools")
        }
    }

    private func iconFor(_ category: String) -> String {
        switch category {
        case "Calm":    return "wind"
        case "Move":    return "figure.walk"
        case "Focus":   return "target"
        case "Reflect": return "pencil.and.scribble"
        case "Reset":   return "arrow.clockwise"
        default:        return "circle"
        }
    }
}

struct CategoryChip: View {
    let label: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon).font(.caption2)
                Text(label).font(.footnote.weight(.medium))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? Color.blue : Color(.secondarySystemGroupedBackground))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct ToolCard: View {
    let tool: CopingTool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(tool.color.opacity(0.15))
                        .frame(width: 38, height: 38)
                    Image(systemName: tool.icon)
                        .foregroundStyle(tool.color)
                        .font(.system(size: 16, weight: .semibold))
                }
                Spacer()
                Text(tool.durationLabel)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(tool.color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(tool.color.opacity(0.12))
                    .clipShape(Capsule())
            }

            Text(tool.title)
                .font(.subheadline.weight(.medium))
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            Text(tool.description)
                .font(.caption.weight(.regular))
                .foregroundStyle(.secondary)
                .lineLimit(3)

            Spacer()

            HStack {
                Text(tool.category)
                    .font(.caption2.weight(.regular))
                    .foregroundStyle(tool.color)
                Spacer()
                Image(systemName: "arrow.right.circle.fill")
                    .foregroundStyle(tool.color.opacity(0.6))
                    .font(.footnote)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 160, alignment: .topLeading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: tool.color.opacity(0.06), radius: 4, y: 2)
    }
}
