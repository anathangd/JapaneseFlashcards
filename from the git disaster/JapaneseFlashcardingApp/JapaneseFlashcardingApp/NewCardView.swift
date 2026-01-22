//
//  NewCardView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import Foundation
import SwiftUI
import SwiftData

struct NewCardView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext  // Access SwiftData
    let stack: Stack
    // var selectedStack: Stack?  // Stack where the card should be added
    @State private var frontText = ""
    @State private var backText = ""
    @State private var hiraganaText = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Front")) {
                    TextField("Enter front content", text: $frontText)
                }
                Section(header: Text("Hiragana")) {
                    TextField("Enter hiragana (optional)", text: $hiraganaText)
                }
                Section(header: Text("Back")) {
                    TextEditor(text: $backText)
                        .frame(height: 450, alignment: .topLeading)
                }
            }
            .navigationTitle("New Card")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let newCard = Card(front: frontText, back: backText, level: 0, hiragana: hiraganaText)
                        
                        newCard.stacks.append(stack)
                        modelContext.insert(newCard)  // Save the new card
                        
                        stack.cards.append(newCard)
                        modelContext.insert(stack)

                        let fetchRequest = FetchDescriptor<Stack>()
                        let masterStack: Stack
                        let level0Stack: Stack

                        // Try to fetch the Master Stack, if it doesn't exist, create it
                        if let existingMasterStack = try? modelContext.fetch(fetchRequest).first(where: { $0.name == "Master Stack" }) {
                            masterStack = existingMasterStack
                            masterStack.cards.append(newCard)
                            modelContext.insert(masterStack)
                            // masterStack.cards.append(newCard2)
                            
                        }

                        // Try to fetch the Level 0 Stack, if it doesn't exist, create it
                        if let existingLevel0Stack = try? modelContext.fetch(fetchRequest).first(where: { $0.name == "Level 0" }) {
                            level0Stack = existingLevel0Stack
                            level0Stack.cards.append(newCard)
                            modelContext.insert(level0Stack)
                            // level0Stack.cards.append(newCard3)
                        }
                        
                        do {
                            try modelContext.save()  // 💾 Ensure it saves
                            print("✅ modelContext Saved!")
                        } catch {
                            print("❌ Error saving: \(error.localizedDescription)")
                        }
                        dismiss()
                    }
                    .disabled(frontText.isEmpty || backText.isEmpty)
                }
            }
        }
    }
}


//#Preview {
//    NewCardView()
//}
