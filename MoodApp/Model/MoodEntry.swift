//
//  MoodEntry.swift
//  MoodApp
//
//  Created by Sasha Soldatov on 07.09.2025.
//

import Foundation

struct MoodEntry: Identifiable, Codable {
    let id = UUID()
    let date: Date
    let mood: Mood
    let note: String
    let createdAt: Date
    
    init(date: Date, mood: Mood, note: String = "") {
        self.date = Calendar.current.startOfDay(for: date)
        self.mood = mood
        self.note = note
        self.createdAt = Date()
    }
}


extension Date {
    var startofDay: Date {
        return Calendar.current.startOfDay(for: self)
    }
    
    var dayOfWeek: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: self)
    }
    
    var shortDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: self)
    }
    
}
