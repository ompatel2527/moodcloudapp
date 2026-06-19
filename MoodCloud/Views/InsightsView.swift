import SwiftUI

// MARK: - Main view

struct InsightsView: View {
    @State private var insights: [MLInsight] = []
    @State private var recommendations: [HealthRecommendation] = []
    @State private var isLoading = true
    @State private var errorMessage: String? = nil

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    loadingView
                } else if let err = errorMessage {
                    offlineView(message: err)
                } else {
                    contentList
                }
            }
            .navigationTitle("AI Insights")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { Task { await load() } } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
        .task { await load() }
    }

    // MARK: Sub-views

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text("Analysing your mood patterns…")
                .foregroundStyle(.secondary)
                .font(.subheadline.weight(.regular))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func offlineView(message: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "wifi.slash")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("Backend unavailable")
                .font(.subheadline.weight(.medium))
            Text(message)
                .font(.subheadline.weight(.regular))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Button("Retry") { Task { await load() } }
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var contentList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {

                // Health recommendations (high priority first)
                if !recommendations.isEmpty {
                    sectionHeader(title: "Health Recommendations", icon: "cross.case.fill", color: .pink)
                    ForEach(recommendations.sorted { priorityOrder($0.priority) < priorityOrder($1.priority) }) { rec in
                        RecommendationCard(recommendation: rec)
                    }
                }

                // ML insights grouped by category
                let warnings     = insights.filter { $0.category == "warning" }
                let patterns     = insights.filter { $0.category == "pattern" }
                let achievements = insights.filter { $0.category == "achievement" }
                let mlStatus     = insights.filter { $0.category == "ml_status" || $0.category == "onboarding" }

                if !warnings.isEmpty {
                    sectionHeader(title: "Alerts", icon: "exclamationmark.triangle.fill", color: .orange)
                    ForEach(warnings) { InsightCard(insight: $0) }
                }

                if !patterns.isEmpty {
                    sectionHeader(title: "Your Patterns", icon: "chart.line.uptrend.xyaxis", color: .blue)
                    ForEach(patterns) { InsightCard(insight: $0) }
                }

                if !achievements.isEmpty {
                    sectionHeader(title: "Achievements", icon: "star.fill", color: .yellow)
                    ForEach(achievements) { InsightCard(insight: $0) }
                }

                if !mlStatus.isEmpty {
                    sectionHeader(title: "AI Status", icon: "brain.head.profile", color: .purple)
                    ForEach(mlStatus) { InsightCard(insight: $0) }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private func sectionHeader(title: String, icon: String, color: Color) -> some View {
        Label(title, systemImage: icon)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(color)
            .padding(.top, 8)
    }

    // MARK: Load

    private func load() async {
        isLoading = true
        errorMessage = nil
        async let insightsFetch     = MoodCloudAPI.shared.fetchInsights()
        async let recommendFetch    = MoodCloudAPI.shared.fetchHealthRecommendations()
        do {
            let (ins, recs) = try await (insightsFetch, recommendFetch)
            insights        = ins
            recommendations = recs
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func priorityOrder(_ p: String) -> Int {
        switch p { case "high": return 0; case "medium": return 1; default: return 2 }
    }
}

// MARK: - Insight card

struct InsightCard: View {
    let insight: MLInsight

    var icon: String {
        switch insight.category {
        case "warning":     return "exclamationmark.triangle.fill"
        case "achievement": return "star.fill"
        case "ml_status":   return "brain.head.profile"
        case "onboarding":  return "chart.bar.doc.horizontal"
        default:            return "waveform.path.ecg"
        }
    }

    var accent: Color {
        switch insight.category {
        case "warning":     return .orange
        case "achievement": return .yellow
        case "ml_status":   return .purple
        default:            return .blue
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(accent.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .foregroundStyle(accent)
                    .font(.system(size: 20))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(insight.title)
                    .font(.subheadline.weight(.medium))
                Text(insight.body)
                    .font(.caption.weight(.regular))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Recommendation card

struct RecommendationCard: View {
    let recommendation: HealthRecommendation

    var borderColor: Color {
        switch recommendation.priority {
        case "high":   return .red
        case "medium": return .orange
        default:       return .green
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(borderColor.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: recommendation.icon)
                    .foregroundStyle(borderColor)
                    .font(.system(size: 20))
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(recommendation.title)
                        .font(.subheadline.weight(.medium))
                    Spacer()
                    Text(recommendation.priority.uppercased())
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(borderColor)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(borderColor.opacity(0.15))
                        .clipShape(Capsule())
                }
                Text(recommendation.body)
                    .font(.caption.weight(.regular))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(borderColor.opacity(0.4), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

#Preview {
    InsightsView()
}
