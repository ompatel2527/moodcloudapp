//
//  MoodButton.swift
//  MoodCloud
//
//  Created by Om Jatinchandra Patel on 5/26/26.
//

import SwiftUI

struct MoodButton: View {
    let emoji: String
    let title: String
    let isSelected: Bool
    let action: () -> Void

    private var moodColor: Color {
        MoodMeta.color(for: title.lowercased())
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(emoji)
                    .font(.system(size: 32))
                    .scaleEffect(isSelected ? 1.15 : 1.0)
                    .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isSelected)

                Text(title)
                    .font(.system(size: 11, weight: .regular))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                isSelected
                ? moodColor.opacity(0.15)
                : Color(.secondarySystemGroupedBackground)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? moodColor.opacity(0.6) : Color.clear, lineWidth: 2)
            )
            .shadow(color: isSelected ? moodColor.opacity(0.15) : .clear, radius: 6, y: 2)
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.25), value: isSelected)
    }
}
