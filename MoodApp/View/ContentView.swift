//
//  ContentView.swift
//  MoodApp
//
//  Created by Sasha Soldatov on 07.09.2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = MoodViewModel()
    
    var body: some View {
        TabView {
            MoodCalendarView()
                .environmentObject(viewModel)
                .tabItem {
                    Image(systemName: "calendar")
                    Text("Календарь")
                }
            
            
            MoodStatisticsView()
                .environmentObject(viewModel)
                .tabItem {
                    Image(systemName: "chart.bar")
                    Text("Статистика")
                }
        }
    }
}

#Preview {
    ContentView()
}
