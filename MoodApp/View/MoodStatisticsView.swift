//
//  MoodStatisticsView.swift
//  MoodApp
//
//  Created by Sasha Soldatov on 13.09.2025.
//

import SwiftUI

struct MoodStatisticsView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    @State private var selectedPeriod: StatisticPeriod = .month
    
    var body: some View {
        NavigationView() {
            ScrollView {
                VStack(spacing: 24) {
                    // Period selector
                    PeriodSelector(selectedPeriod: $selectedPeriod)
                    
                    // Quick stats cards
                    QuickStatsView(period: selectedPeriod)
                    
                    // Mood distribution chart
                    MoodDistributionView(period: selectedPeriod)
                    
                    // Recent entries
                    RecentEntriesView()
                    
                    Spacer(minLength: 20)
                }
                .padding()
            }
            .navigationTitle("Статистика")
        }
    }
}

struct PeriodSelector: View {
    @Binding var selectedPeriod: StatisticPeriod
    
    var body: some View {
        Picker("Период", selection: $selectedPeriod) {
            ForEach(StatisticPeriod.allCases, id: \.self) { period in
                Text(period.rawValue).tag(period)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
    }
}

struct QuickStatsView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    let period: StatisticPeriod
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Быстрая статистика")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 16) {
                StatCard(
                    title: "Записей",
                    value: "\(getEntriesCount())",
                    icon: "calendar",
                    color: .blue
                )
                
                StatCard(
                    title: "Серия",
                    value: "\(moodViewModel.getMoodStreak())",
                    icon: "flame.fill",
                    color: .orange
                )
                
                StatCard(
                    title: "Средний балл",
                    value: String(format: "%.1f", moodViewModel.getAverageMoodScore(for: period)),
                    icon: "chart.line.uptrend.xyaxis",
                    color: .green
                )
                
            }
            
            
        }
    }
    
    private func getEntriesCount() -> Int {
        moodViewModel.getMoodStaticstics(for: period).reduce(0) { $0 + $1.count }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }
}

struct MoodDistributionView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    let period: StatisticPeriod
    
    var statistics: [MoodStatistic] {
        moodViewModel.getMoodStaticstics(for: period)
    }
    
    var body: some View {
        VStack(spacing:16) {
           Text("Распределение настроений")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            if statistics.allSatisfy({ $0.count == 0 }) {
                VStack {
                    Image(systemName: "chart.bar")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    
                    Text("Нет данных за выбранный период")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(height: 120)
            } else {
                VStack(spacing:12) {
                    ForEach(statistics.filter { $0.count > 0 }, id: \.mood.id) { stat in
                        MoodStatRow(statistic: stat)
                    }
                }
            }
        }
    }
}

struct MoodStatRow: View {
    let statistic: MoodStatistic
    
    var body: some View {
        HStack(spacing: 12) {
            Text(statistic.mood.emoji)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(statistic.mood.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                    
                    Text("\(statistic.count)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                }
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 6)
                            .cornerRadius(3)
                        
                        Rectangle()
                            .fill(Color(hex: statistic.mood.color))
                            .frame(width: geometry.size.width * (statistic.percentage / 100), height: 6)
                            .cornerRadius(3)
                    }
                    
                }
                .frame(height: 6)
            }
        }
        .padding(.vertical, 4)
    }
}

struct RecentEntriesView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    
    var recentEntries: [MoodEntry] {
        moodViewModel.moodEntries
            .sorted{ $0.date > $1.date }
            .prefix(5)
            .map { $0 }
    }
    
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Последние записи")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            if recentEntries.isEmpty {
                VStack(spacing:12) {
                    Image(systemName: "clock")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    
                    Text("Записей пока нет 😕")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(height: 100)
            }
            else {
                VStack(spacing: 12) {
                    ForEach(recentEntries) { entry in
                        RecentEntryRow(entry: entry)
                    }
                }
            }
        }
    }
}

struct RecentEntryRow: View {
    let entry: MoodEntry
    
    var body: some View {
        HStack(spacing: 12) {
            Text(entry.mood.emoji)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(entry.mood.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Spacer()
                    
                    Text(entry.date.shortDate)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                if !entry.note.isEmpty {
                    Text(entry.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: entry.mood.color)
                    .opacity(0.1))
        )



    }
}


#Preview {
    MoodStatisticsView()
        .environmentObject(MoodViewModel())
}
