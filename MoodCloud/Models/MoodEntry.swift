//
//  MoodEntry.swift
//  MoodCloud
//
//  Created by Om Jatinchandra Patel on 5/26/26.
//
import Foundation
import SwiftData

@Model
class MoodEntry {
    var mood: String
    var stressLevel: Int
    var energyLevel: Int
    var note: String
    var date: Date

    init(
        mood: String,
        stressLevel: Int,
        energyLevel: Int,
        note: String,
        date: Date = Date()
    ) {
        self.mood = mood
        self.stressLevel = stressLevel
        self.energyLevel = energyLevel
        self.note = note
        self.date = date
    }
}
