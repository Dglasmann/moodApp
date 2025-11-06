//
//  MoodPickerView.swift
//  MoodApp
//
//  Created by Sasha Soldatov on 13.09.2025.
//

import SwiftUI

struct MoodPickerView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    @Environment(\.dismiss) private var dismiss
    
    let selectedDate: Date
    @State private var selectedMood: Mood?
    @State private var noteText: String = ""
    @State private var showingDeleteAlert: Bool = false
    
    private var existingEntry: MoodEntry? {
        moodViewModel.getMoodEntry(for: selectedDate)
    }
    
    private var isToday: Bool {
        Calendar.current.isDate(selectedDate, inSameDayAs: Date())
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Text(isToday ? "Как дела сегодня?" : "Как оно прошло?")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text(selectedDate.shortDate)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top)
                
                // Mood selection grid
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 16) {
                    ForEach(Mood.allCases, id: \.id) { mood in
                        MoodOptionView(
                            mood: mood,
                            isSelected: selectedMood?.id == mood.id
                        ) {
                            selectedMood = mood
                            // Add haptic feedback
                            
                            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                            impactFeedback.impactOccurred()
                        }
                    }
                }
                .padding(.horizontal)
                
                // Note section
                
                if selectedMood != nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Заметка (необязательно)")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        TextField("Что происходило?", text: $noteText, axis: .vertical)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .lineLimit(3...6)
                            .padding(.horizontal)
                    }
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
                
                Spacer()
                
                // Action button
                
                VStack(spacing: 12) {
                    // Save button
                    if let mood = selectedMood {
                        Button(action: saveMood) {
                            Text(existingEntry != nil ? "Обновить настроение" : "Сохранить настроение")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(hex: mood.color))
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }
                    
                    // Delete button (if editing existing entry)
                    if existingEntry != nil {
                        Button(action:{
                            showingDeleteAlert = true
                        }) {
                            Text("Удалить запись")
                                .font(.subheadline)
                                .foregroundStyle(.red)
                        }
                    }
                }
                .padding(.bottom)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
            }
            .alert("Удалить запись?", isPresented: $showingDeleteAlert) {
                Button("Удалить", role: .destructive) {
                    moodViewModel.removeMoodEntry(for: selectedDate)
                    dismiss()
                }
                Button("Отмена", role: .cancel) { }
            } message: {
                Text("Эта запись будет удалена навсегда :(")
            }
        }
        .onAppear() {
            // Load existing entry if available
            if let entry = existingEntry {
                selectedMood = entry.mood
                noteText = entry.note
            }
        }
    }
    
    
    private func saveMood() {
        guard let mood = selectedMood else { return }
        
        moodViewModel.addMoodEntry(date: selectedDate, mood: mood, note: noteText)
        
        //Add haptic feedback
        
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.success)
        
        dismiss()
    }
    
    struct MoodOptionView: View {
        let mood: Mood
        let isSelected: Bool
        let action: () -> Void
        
        var body: some View {
            Button(action: action) {
                VStack(spacing: 8) {
                    Text(mood.emoji)
                        .font(.system(size: 40))
                    
                    Text(mood.name)
                        .font(.caption)
                        .fontWeight(.medium)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.primary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isSelected ? Color(hex: mood.color).opacity(0.2) : Color.gray.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    isSelected ? Color(hex: mood.color) : Color.clear, lineWidth: 2
                                )
                        )
                )
            }
            .buttonStyle(PlainButtonStyle())
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: isSelected)
        }
    }
}

#Preview {
    MoodPickerView(selectedDate: Date())
        .environmentObject(MoodViewModel())
}
