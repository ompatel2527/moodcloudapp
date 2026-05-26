//
//  GuidedReflections.swift
//  MoodCloud
//
//  Created by Om Jatinchandra Patel on 5/26/26.
//
import Foundation
import SwiftData

@Model
class GuidedReflection {
    var suggestionName: String
    var suggestionLabel: String
    var responses: String
    var date: Date

    init(
        suggestionName: String,
        suggestionLabel: String,
        responses: String,
        date: Date = Date()
    ) {
        self.suggestionName = suggestionName
        self.suggestionLabel = suggestionLabel
        self.responses = responses
        self.date = date
    }
}
