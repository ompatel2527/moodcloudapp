//
//  MoodCloudApp.swift
//  MoodCloud
//
//  Created by Om Jatinchandra Patel on 5/24/26.
//

import SwiftUI
import SwiftData

@main
struct MoodCloudApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [MoodEntry.self, GuidedReflection.self])
    }
}
