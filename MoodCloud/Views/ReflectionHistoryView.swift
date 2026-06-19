//
//  ReflectionHistoryView.swift
//  MoodCloud
//
//  Created by Om Jatinchandra Patel on 5/26/26.
//

import SwiftUI
import SwiftData

struct ReflectionHistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GuidedReflection.date, order: .reverse) private var reflections: [GuidedReflection]

    var body: some View {
        NavigationStack {
            Group {
                if reflections.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: 52))
                            .foregroundStyle(.secondary)
                        Text("No reflections yet")
                            .font(.title3.weight(.medium))
                        Text("Complete a guided journaling tool to see your reflections here.")
                            .font(.footnote.weight(.regular))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(reflections) { reflection in
                            NavigationLink(destination: ReflectionDetailView(reflection: reflection)) {
                                ReflectionRow(reflection: reflection)
                                    .listRowBackground(Color(.secondarySystemGroupedBackground))
                            }
                        }
                        .onDelete { offsets in
                            for i in offsets { modelContext.delete(reflections[i]) }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Reflections")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Text("\(reflections.count)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

struct ReflectionRow: View {
    let reflection: GuidedReflection

    var preview: String {
        // Show first answer from responses
        let lines = reflection.responses.components(separatedBy: "\n")
        return lines.first(where: { $0.hasPrefix("A: ") })?.dropFirst(3)
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? reflection.responses
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.purple.opacity(0.12))
                    .frame(width: 40, height: 40)
                Image(systemName: "pencil.and.scribble")
                    .foregroundStyle(.purple)
                    .font(.system(size: 16))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(reflection.suggestionLabel)
                    .font(.subheadline.weight(.regular))
                Text(reflection.date.formatted(.relative(presentation: .named)))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(preview)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ReflectionDetailView: View {
    let reflection: GuidedReflection

    private var qaPairs: [(String, String)] {
        let blocks = reflection.responses.components(separatedBy: "\n\n")
        return blocks.compactMap { block -> (String, String)? in
            let lines = block.components(separatedBy: "\n")
            guard lines.count >= 2,
                  lines[0].hasPrefix("Q: "),
                  lines[1].hasPrefix("A: ") else { return nil }
            let q = String(lines[0].dropFirst(3))
            let a = String(lines[1].dropFirst(3))
            return (q, a)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(reflection.suggestionLabel)
                        .font(.title2.weight(.medium))
                    Text(reflection.date.formatted(.dateTime.weekday(.wide).month().day().hour().minute()))
                        .font(.subheadline.weight(.regular))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal)

                ForEach(Array(qaPairs.enumerated()), id: \.offset) { i, pair in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Text("\(i + 1)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(width: 22, height: 22)
                                .background(Color.purple)
                                .clipShape(Circle())
                            Text(pair.0)
                                .font(.footnote.weight(.regular))
                                .foregroundStyle(.secondary)
                        }

                        Text(pair.1.isEmpty ? "No response" : pair.1)
                            .font(.body)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
    }
}
