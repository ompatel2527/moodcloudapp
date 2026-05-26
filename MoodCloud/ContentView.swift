//
//  ContentView.swift
//  MoodCloud
//
//  Created by Om Jatinchandra Patel on 5/24/26.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            MoodLogView()
                .tabItem {
                    Label("Log", systemImage: "plus.circle.fill")
                }
                .tag(1)

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "calendar")
                }
                .tag(2)

            ReflectionHistoryView()
                .tabItem {
                    Label("Journal", systemImage: "book.closed.fill")
                }
                .tag(3)

            CopingToolsView()
                .tabItem {
                    Label("Tools", systemImage: "heart.fill")
                }
                .tag(4)
        }
        .tint(.blue)
    }
}

#Preview {
    ContentView()
}
