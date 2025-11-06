//
//  Mood.swift
//  MoodApp
//
//  Created by Sasha Soldatov on 07.09.2025.
//

import Foundation

struct Mood: Codable, Identifiable, CaseIterable {
    let id: String
    let emoji: String
    let name: String
    let color: String // hex color
    
    
    static let allCases: [Mood] = [
        Mood(id: "amazing", emoji: "😍", name: "Потрясающе", color: "#FF6B6B"),
        Mood(id: "happy", emoji: "😄", name: "Счастливо", color: "#4ECDC4"),
        Mood(id: "good", emoji: "☺️", name: "Хорошо", color: "#45B7D1"),
        Mood(id: "okay", emoji: "😌", name: "Нормально", color: "#96CEB4"),
        Mood(id: "meh", emoji: "🤨", name: "Так себе", color: "#FFEAA7"),
        Mood(id: "bad", emoji: "😓", name: "Плохо", color: "#DDA0DD"),
        Mood(id: "terrible", emoji: "😭", name: "Ужасно", color: "#FF7675")
    ]
    
    static func getMood(by id: String) -> Mood? {
        return allCases.first(where: { $0.id == id })
    }
}
