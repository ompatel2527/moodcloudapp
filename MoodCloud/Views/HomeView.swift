//
//  HomeView.swift
//  MoodCloud
//
//  Created by Om Jatinchandra Patel on 5/26/26.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Query(sort: \MoodEntry.date, order: .reverse) private var entries: [MoodEntry]
    @Query(sort: \GuidedReflection.date, order: .reverse) private var reflections: [GuidedReflection]

    var latestEntry: MoodEntry? { entries.first }

    private var streakCount: Int {
        guard !entries.isEmpty else { return 0 }
        var streak = 1
        var prev = Calendar.current.startOfDay(for: entries[0].date)
        for entry in entries.dropFirst() {
            let day = Calendar.current.startOfDay(for: entry.date)
            let diff = Calendar.current.dateComponents([.day], from: day, to: prev).day ?? 0
            if diff == 1 { streak += 1; prev = day }
            else if diff > 1 { break }
        }
        return streak
    }

    private var averageStress: Double {
        guard !entries.isEmpty else { return 0 }
        let recent = Array(entries.prefix(7))
        return Double(recent.map(\.stressLevel).reduce(0, +)) / Double(recent.count)
    }

    private var moodEmoji: String {
        guard let mood = latestEntry?.mood else { return "🌤️" }
        return MoodMeta.emoji(for: mood)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    // Hero header
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(greetingText)
                                .font(.system(size: 26, weight: .medium))
                            Text(Date().formatted(.dateTime.weekday(.wide).month().day()))
                                .font(.subheadline.weight(.regular))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        ZStack {
                            Circle()
                                .fill(LinearGradient(
                                    colors: [Color.blue.opacity(0.2), Color.purple.opacity(0.2)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 52, height: 52)
                            Text(moodEmoji)
                                .font(.system(size: 28))
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)

                    // Streak + stats row
                    HStack(spacing: 12) {
                        StatPill(icon: "flame.fill", color: .orange,
                                 value: "\(streakCount)", label: "day streak")
                        StatPill(icon: "chart.bar.fill", color: .blue,
                                 value: "\(entries.count)", label: "check-ins")
                        StatPill(icon: "brain.head.profile", color: .purple,
                                 value: "\(reflections.count)", label: "reflections")
                    }
                    .padding(.horizontal)

                    // Latest mood card
                    if let entry = latestEntry {
                        LatestMoodCard(entry: entry)
                            .padding(.horizontal)
                    } else {
                        EmptyStateCard()
                            .padding(.horizontal)
                    }

                    // Stress trend
                    if entries.count >= 2 {
                        StressTrendCard(entries: Array(entries.prefix(7).reversed()))
                            .padding(.horizontal)
                    }

                    // Log mood CTA
                    NavigationLink(destination: MoodLogView()) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                            Text("Log Today's Mood")
                                .font(.subheadline.weight(.medium))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(colors: [.blue, .purple],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .shadow(color: .blue.opacity(0.3), radius: 8, y: 4)
                    }
                    .padding(.horizontal)

                    // Recent entries mini list
                    if !entries.isEmpty {
                        RecentEntriesSection(entries: Array(entries.prefix(5)))
                            .padding(.horizontal)
                    }
                }
                .padding(.bottom, 32)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("MoodCloud")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning ☀️"
        case 12..<17: return "Good afternoon 🌤️"
        case 17..<21: return "Good evening 🌇"
        default: return "Good night 🌙"
        }
    }
}

// MARK: - Sub-components

struct StatPill: View {
    let icon: String
    let color: Color
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(color)
                Text(value)
                    .font(.system(size: 17, weight: .medium))
            }
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct LatestMoodCard: View {
    let entry: MoodEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Latest Check-in", systemImage: "clock.fill")
                    .font(.caption.weight(.regular))
                    .foregroundStyle(.secondary)
                Spacer()
                Text(entry.date.formatted(.relative(presentation: .named)))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            HStack(alignment: .center, spacing: 16) {
                ZStack {
                    Circle()
                        .fill(MoodMeta.color(for: entry.mood).opacity(0.15))
                        .frame(width: 64, height: 64)
                    Text(MoodMeta.emoji(for: entry.mood))
                        .font(.system(size: 36))
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(entry.mood.capitalized)
                        .font(.title2.weight(.medium))

                    HStack(spacing: 12) {
                        MiniGauge(label: "Stress", value: entry.stressLevel,
                                  color: stressColor(entry.stressLevel))
                        MiniGauge(label: "Energy", value: entry.energyLevel,
                                  color: energyColor(entry.energyLevel))
                    }
                }
            }

            if !entry.note.isEmpty {
                Text(entry.note)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.tertiarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
    }

    private func stressColor(_ v: Int) -> Color {
        v >= 4 ? .red : v == 3 ? .orange : .green
    }
    private func energyColor(_ v: Int) -> Color {
        v <= 2 ? .red : v == 3 ? .orange : .green
    }
}

struct MiniGauge: View {
    let label: String
    let value: Int
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
            HStack(spacing: 3) {
                ForEach(1...5, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(i <= value ? color : Color(.systemFill))
                        .frame(width: 14, height: 6)
                }
            }
        }
    }
}

struct StressTrendCard: View {
    let entries: [MoodEntry]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("7-Day Stress Trend", systemImage: "waveform.path.ecg")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            HStack(alignment: .bottom, spacing: 6) {
                ForEach(Array(entries.enumerated()), id: \.offset) { _, entry in
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(barColor(entry.stressLevel))
                            .frame(width: 28, height: CGFloat(entry.stressLevel) * 14)
                        Text(entry.date.formatted(.dateTime.weekday(.narrow)))
                            .font(.system(size: 9))
                            .foregroundStyle(.tertiary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 80, alignment: .bottom)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func barColor(_ v: Int) -> Color {
        v >= 4 ? .red.opacity(0.8) : v == 3 ? .orange.opacity(0.8) : .green.opacity(0.8)
    }
}

struct EmptyStateCard: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "cloud.sun.fill")
                .font(.system(size: 40))
                .foregroundStyle(.blue.gradient)
            Text("No moods logged yet")
                .font(.subheadline.weight(.medium))
            Text("Log your first check-in to see insights here.")
                .font(.footnote.weight(.regular))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

struct RecentEntriesSection: View {
    let entries: [MoodEntry]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Recent")
                .font(.subheadline.weight(.medium))

            ForEach(entries) { entry in
                HStack(spacing: 12) {
                    Text(MoodMeta.emoji(for: entry.mood))
                        .font(.title3)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.mood.capitalized)
                            .font(.subheadline.weight(.regular))
                        Text(entry.date.formatted(.relative(presentation: .named)))
                            .font(.caption.weight(.regular))
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    HStack(spacing: 8) {
                        Label("\(entry.stressLevel)", systemImage: "bolt.fill")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                        Label("\(entry.energyLevel)", systemImage: "battery.75percent")
                            .font(.caption2)
                            .foregroundStyle(.green)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}
