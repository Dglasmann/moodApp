//
//  MoodViewModel.swift
//  MoodApp
//
//  Created by Sasha Soldatov on 08.09.2025.
//

import Foundation

class MoodViewModel: ObservableObject {
    @Published var moodEntries: [MoodEntry] = []
    @Published var selectedDate: Date = Date()
    @Published var showingMoodPicker: Bool = false
    
    private let userDefaults = UserDefaults.standard
    private let moodEntriesKey = "moodEntries"
    
    init() {
        loadMoodEntries()
    }
    
    // MARK: CRUD operations
    
    func addMoodEntry(date: Date = Date(), mood: Mood, note: String = "") {
        
        let newEntry = MoodEntry(date: date, mood: mood, note: note)
        moodEntries.append(newEntry)
        saveMoodEntries()
        
    }
    
    func removeMoodEntry(for date: Date) {
        let startOfDay = Calendar.current.startOfDay(for: date)
        
        moodEntries.removeAll { Calendar.current.startOfDay(for: $0.date) == startOfDay }
        saveMoodEntries()
    }
    
    func getMoodEntry(for date: Date) -> MoodEntry? {
        let startOfDay = Calendar.current.startOfDay(for: date)
        
        return moodEntries.first { Calendar.current.startOfDay(for: $0.date) == startOfDay }
    }
    
    // MARK: statistics
    
    func getMoodStaticstics(for period: StatisticPeriod = .month) -> [MoodStatistic] {
        let filteredEntries = getEntriesForPeriod(period)
        let moodCounts = Dictionary(grouping: filteredEntries) { $0.mood.id }
        
        return Mood.allCases.map { mood in
            let count = moodCounts[mood.id]?.count ?? 0
            let percentage = filteredEntries.isEmpty ? 0: Double(count) / Double(filteredEntries.count) * 100
            return MoodStatistic(mood: mood, count: count, percentage: percentage)
        }.sorted { $0.count > $1.count }
    }
    
    func getAverageMoodScore(for period: StatisticPeriod = .month) -> Double {
        let entries = getEntriesForPeriod(period) // получаем определенные эмоции за период (массив)
        guard !entries.isEmpty else { return 0 }
        
        let totalScore = entries.reduce(0) { sum, entry in
            
            let moodIndex = Mood.allCases.firstIndex { $0.id == entry.mood.id } ?? 0 // Находим позицию (индекс) настроения в массиве allCases по его id
            // Если не найдено, используем 0 как значение по умолчанию
            return sum + (7 - moodIndex)
            
        }
        
        return Double(totalScore) / Double(entries.count)
    }
    
    func getMoodStreak() -> Int {
        let sortedEntries = moodEntries.sorted { $0.date > $1.date }
        var streak = 0
        var currentDate = Date().startofDay
        
        for entry in sortedEntries {
            if Calendar.current.startOfDay(for: entry.date) == currentDate {
                streak += 1
                currentDate = Calendar.current.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
            } else {
                break
            }
        }
        return streak
    }
    
    
    private func getEntriesForPeriod(_ period: StatisticPeriod) -> [MoodEntry] {
        let calendar = Calendar.current
        let now = Date()
        
        switch period {
        case .week:
            let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
            return moodEntries.filter { $0.date >= weekAgo }
            
        case .month:
            let monthAgo = calendar.date(byAdding: .month, value: -1, to: now) ?? now
            return moodEntries.filter { $0.date >= monthAgo }
        
        case .year:
            let yearAgo = calendar.date(byAdding: .year, value: -1 , to: now) ?? now
            return moodEntries.filter{ $0.date >= yearAgo }
            
        case .all:
            return moodEntries
        }
        
    
    }
    
    //MARK: - Data Persistence
    
    private func saveMoodEntries() {
        if let data = try? JSONEncoder().encode(moodEntries) {
            userDefaults.set(data, forKey: moodEntriesKey)
        }
    }
    
    private func loadMoodEntries() {
        if let data = userDefaults.data(forKey: moodEntriesKey),
           let decoded = try? JSONDecoder().decode([MoodEntry].self, from: data) {
            moodEntries = decoded
        }
    }
    }

// MARK: Supporting types

struct MoodStatistic {
    let mood: Mood
    let count: Int
    let percentage: Double
}

enum StatisticPeriod: String, CaseIterable {
    case week = "Неделя"
    case month = "Месяц"
    case year = "Год"
    case all = "Все время"
}
