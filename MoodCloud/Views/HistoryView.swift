//
//  HistoryView.swift
//  MoodCloud
//
//  Created by Om Jatinchandra Patel on 5/26/26.
//


import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MoodEntry.date, order: .reverse) private var entries: [MoodEntry]

    @State private var filterMood: String? = nil
    @State private var searchText = ""

    private var allMoods: [String] {
        Array(Set(entries.map(\.mood))).sorted()
    }

    private var filtered: [MoodEntry] {
        entries.filter { entry in
            let moodMatch = filterMood == nil || entry.mood == filterMood
            let searchMatch = searchText.isEmpty
                || entry.mood.localizedCaseInsensitiveContains(searchText)
                || entry.note.localizedCaseInsensitiveContains(searchText)
            return moodMatch && searchMatch
        }
    }

    private var groupedEntries: [(String, [MoodEntry])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filtered) { entry in
            calendar.startOfDay(for: entry.date)
        }
        return grouped
            .sorted { $0.key > $1.key }
            .map { (formatSectionDate($0.key), $0.value.sorted { $0.date > $1.date }) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Search moods or notes…", text: $searchText)
                }
                .padding(10)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 4)

                // Mood filter chips
                if !allMoods.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(label: "All", emoji: "🌤️", isSelected: filterMood == nil) {
                                filterMood = nil
                            }
                            ForEach(allMoods, id: \.self) { mood in
                                FilterChip(
                                    label: mood.capitalized,
                                    emoji: MoodMeta.emoji(for: mood),
                                    isSelected: filterMood == mood
                                ) {
                                    filterMood = filterMood == mood ? nil : mood
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                    }
                }

                Divider()

                // Entries list
                if filtered.isEmpty {
                    VStack(spacing: 12) {
                        Spacer()
                        Image(systemName: "calendar.badge.exclamationmark")
                            .font(.system(size: 44))
                            .foregroundStyle(.secondary)
                        Text("No entries found")
                            .font(.subheadline.weight(.medium))
                        Text("Try adjusting your search or filters.")
                            .font(.footnote.weight(.regular))
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(groupedEntries, id: \.0) { section, sectionEntries in
                            Section(section) {
                                ForEach(sectionEntries) { entry in
                                    HistoryEntryRow(entry: entry)
                                        .listRowBackground(Color(.secondarySystemGroupedBackground))
                                }
                                .onDelete { offsets in
                                    deleteEntries(sectionEntries, at: offsets)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Text("\(filtered.count) entries")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private func formatSectionDate(_ date: Date) -> String {
        if Calendar.current.isDateInToday(date) { return "Today" }
        if Calendar.current.isDateInYesterday(date) { return "Yesterday" }
        return date.formatted(.dateTime.weekday(.wide).month(.wide).day())
    }

    private func deleteEntries(_ sectionEntries: [MoodEntry], at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(sectionEntries[index])
        }
    }
}

struct FilterChip: View {
    let label: String
    let emoji: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(emoji).font(.footnote)
                Text(label).font(.footnote.weight(.medium))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isSelected
                        ? Color.blue.opacity(0.15)
                        : Color(.tertiarySystemGroupedBackground))
            .foregroundStyle(isSelected ? .blue : .primary)
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(isSelected ? Color.blue.opacity(0.4) : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct HistoryEntryRow: View {
    let entry: MoodEntry

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(MoodMeta.color(for: entry.mood).opacity(0.15))
                    .frame(width: 44, height: 44)
                Text(MoodMeta.emoji(for: entry.mood))
                    .font(.title3)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(entry.mood.capitalized)
                        .font(.subheadline.weight(.regular))
                    Spacer()
                    Text(entry.date.formatted(.dateTime.hour().minute()))
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }

                HStack(spacing: 10) {
                    Label("\(entry.stressLevel)/5", systemImage: "bolt.fill")
                        .font(.caption)
                        .foregroundStyle(entry.stressLevel >= 4 ? .red : .orange)
                    Label("\(entry.energyLevel)/5", systemImage: "battery.75percent")
                        .font(.caption)
                        .foregroundStyle(entry.energyLevel <= 2 ? .red : .green)
                }

                if !entry.note.isEmpty {
                    Text(entry.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
