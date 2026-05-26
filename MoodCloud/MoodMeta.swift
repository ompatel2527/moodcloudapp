//
//  MoodMeta.swift
//  MoodCloud
//
//  Created by Om Jatinchandra Patel on 5/26/26.
//

import SwiftUI

struct MoodMeta {
    static let all: [(emoji: String, name: String, color: Color)] = [
        ("😰", "stressed",    .red),
        ("😟", "anxious",     .orange),
        ("😴", "tired",       .indigo),
        ("😩", "overwhelmed", .purple),
        ("😌", "calm",        .teal),
        ("⚡️", "motivated",   .yellow),
        ("😔", "sad",         .blue),
        ("😐", "distracted",  .gray),
        ("😶", "low",         .cyan),
        ("😊", "happy",       .green),
        ("😡", "angry",       .red),
        ("😐", "okay",        .gray),
    ]

    static func emoji(for mood: String) -> String {
        all.first { $0.name == mood.lowercased() }?.emoji ?? "🌤️"
    }

    static func color(for mood: String) -> Color {
        all.first { $0.name == mood.lowercased() }?.color ?? .blue
    }
}
