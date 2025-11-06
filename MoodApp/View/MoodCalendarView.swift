//
//  MoodCalendarView.swift
//  MoodApp
//
//  Created by Sasha Soldatov on 10.09.2025.
//

import SwiftUI

struct MoodCalendarView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    @State private var selectedDate = Date()
    
    var body: some View {
        NavigationView {
            VStack {
                // Todays' mood selection
                TodayMoodSelection()
                
                Divider()
                
                CalendarView(selectedDate: $selectedDate)
                
                Spacer()
            }
            .navigationTitle("Дневник настроения")
            .sheet(isPresented: $moodViewModel.showingMoodPicker) {
                MoodPickerView(selectedDate: selectedDate)
                    .environmentObject(moodViewModel)
            }
        }
    }
}

struct TodayMoodSelection: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    
    var todayEntry: MoodEntry? {
        moodViewModel.getMoodEntry(for: Date())
    }
    
    var body: some View {
        VStack {
            Text("Как дела сегодня?")
                .font(.title2)
                .fontWeight(.medium)
            
            if let entry = todayEntry {
                // Show today's mood
                
                VStack(spacing: 8) {
                    Text(entry.mood.emoji)
                        .font(.system(size: 60))
                    
                    Text(entry.mood.name)
                        .font(.title3)
                        .fontWeight(.medium)
                    
                    if !entry.note.isEmpty {
                        Text(entry.note)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    
                    Button("Изменить") {
                        moodViewModel.showingMoodPicker = true
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(hex: entry.mood.color).opacity(0.1))
                )
            } else {
                // Add mood button
                Button(action: {
                    moodViewModel.showingMoodPicker = true
                }) {
                    VStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 40))
                        
                        Text("Отметить настроение")
                            .font(.headline)
                    }
                    .foregroundStyle(.blue)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 40)
                            .fill(Color.blue.opacity(0.1))
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding()
    }
}


struct CalendarView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    @Binding var selectedDate: Date
    @State private var currentMonth = Date()
    
    private let calendar = Calendar.current
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter
    }()
    
    var body: some View {
        VStack {
            //Month navigation
            HStack {
                Button(action: previousMonth) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundStyle(.blue)
                }
                
                Spacer()
                
                Text(dateFormatter.string(from: currentMonth))
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button(action: nextMonth) {
                    Image(systemName: "chevron.right")
                        .font(.title2)
                        .foregroundStyle(.blue)
                }
            }
            .padding(.horizontal)
            
            // Calendar grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                //Weekday headers
                
                ForEach(["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"], id: \.self) { day in
                    Text(day)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                        .frame(height: 20)
                    
                }
                
                // Calendar days
                ForEach(getDaysInMonth(), id: \.self) { date in
                    CalendarDayView(date: date, selectedDate: $selectedDate)
                        .environmentObject(moodViewModel)
                    
                }
            }
                
            .padding(.horizontal)
            }
        }
    
    private func previousMonth() {
            currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
        }

    private func nextMonth() {
            currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
        }
    
    private func getDaysInMonth() -> [Date] {
        guard let monthRange = calendar.range(of: .day, in: .month, for: currentMonth),
              let firstDayOfMonth = calendar.dateInterval(of: .month, for: currentMonth)?.start else {
            return []
        }
        
        let firstWeekDay = calendar.component(.weekday, from: firstDayOfMonth)
        
        let adjustedFirstWeekday = (firstWeekDay + 5) % 7
        
        var days: [Date] = []
        
        // Add empty days for the beginning of the month
        
        for _ in 0..<adjustedFirstWeekday {
            days.append(Date.distantPast)
        }
        
        
        // Add days of the month
        
        for day in 1...monthRange.count {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth) {
                days.append(date)
            }
        }
        return days
    }
    
}


struct CalendarDayView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    
    let date: Date
    @Binding var selectedDate: Date
    
    private let calendar = Calendar.current
    
    var moodEntry: MoodEntry? {
        moodViewModel.getMoodEntry(for: date)
    }
    
    var isToday: Bool {
        calendar.isDate(date, inSameDayAs: Date())
    }
    
    var isCurrentMonth: Bool {
        date != Date.distantPast
    }
    
    var body: some View {
        Button(action: {
                    if isCurrentMonth {
                        selectedDate = date
                        moodViewModel.selectedDate = date
                        moodViewModel.showingMoodPicker = true
                    }
                }) {
                    VStack(spacing: 2) {
                        if isCurrentMonth {
                            Text("\(calendar.component(.day, from: date))")
                                .font(.system(size: 12, weight: isToday ? .bold : .regular))
                                .foregroundColor(isToday ? .white : .primary)
                            
                            if let entry = moodEntry {
                                Text(entry.mood.emoji)
                                    .font(.system(size: 16))
                            } else {
                                Circle()
                                    .fill(Color.clear)
                                    .frame(width: 16, height: 16)
                            }
                        } else {
                            Text("")
                                .frame(height: 32)
                        }
                    }
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(isToday ? Color.blue : Color.clear)
                    )
                }
                .buttonStyle(PlainButtonStyle())
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}


    
    
#Preview {
    MoodCalendarView()
        .environmentObject(MoodViewModel())
}
