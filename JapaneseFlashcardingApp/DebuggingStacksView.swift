//
//  DebuggingStacksView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-06.
//

import SwiftUI
import SwiftData

struct DebuggingStacksView: View {
    @Environment(\.modelContext) private var modelContext
    @Query var stacks: [Stack]
    
    var body: some View {
        NavigationView {
            List(stacks, id: \.id) { stack in
                
                //Delete button
//                if stack.cards.isEmpty {
//                    Button(action: {
//                        deleteEmptyStack(stack: stack)
//                    }) {
//                        Text("Delete Empty Stack \(stack.name)")
//                            .font(.body)
//                            .padding(15)
//                            .background(Color.red)
//                            .foregroundColor(.white)
//                            .cornerRadius(5)
//                    
//                    }
//                }
                
                // Button to move all cards to Level 0
//                Button(action: {
//                    moveCardsToLevel0(stack: stack)
//                }) {
//                    Text("Move to Level 0")
//                        .font(.body)
//                        .padding(5)
//                        .background(Color.blue)
//                        .foregroundColor(.white)
//                        .cornerRadius(5)
//                }
                
                // Button to remove all cards from the stack
//                        Button(action: {
//                            removeAllCards(from: stack)
//                        }) {
//                            Text("Remove All Cards")
//                                .font(.body)
//                                .padding(5)
//                                .background(Color.orange)
//                                .foregroundColor(.white)
//                                .cornerRadius(5)
//                        }

                
                NavigationLink(destination: StackView(stack: stack)) {
                    VStack(alignment: .leading) {
                        Text(stack.name)
                            .font(.headline)
                        Text("\(stack.cards.count) cards")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        if let topCard = stack.cards.first {
                            Text("next review date: \(formattedDate(topCard.nextReviewDate))")
                                .font(.subheadline)
                                .foregroundColor(.blue)
                        }
                    }
                }
                .padding(.vertical, 5)
            }
            .navigationTitle("All Stacks")
        }
    }
    
    // Move all cards from a given stack to Level 0
    func moveCardsToLevel0(stack: Stack) {
        if let level0Stack = try? modelContext.fetch(FetchDescriptor<Stack>()).first(where: { $0.name == "Level 0" }) {
            // Move each card from the stack to Level 0
            for card in stack.cards {
                card.level = 0
                card.nextReviewDate = Date() // Reset next review date to now (optional)
                level0Stack.cards.append(card)
            }
            
            // Save changes to Level 0 stack
            modelContext.insert(level0Stack)
            
            // Clear the original stack's cards
            stack.cards.removeAll()
            
            // Save changes to the original stack
            modelContext.insert(stack)
            
            // Save the context
            try? modelContext.save()
        }
    }
    
    // Remove all cards from the stack
    func removeAllCards(from stack: Stack) {
        stack.cards.removeAll()
        modelContext.insert(stack)
    }
    
    // Delete a stack if it is empty
    func deleteEmptyStack(stack: Stack) {
        print("deleting empty stack")
        if stack.cards.isEmpty {
            modelContext.delete(stack)
            try? modelContext.save()
        }
    }

    func formattedDate(_ date: Date?) -> String {
        guard let date = date else { return "N/A" }
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short
        // dateFormatter.timeStyle = .short
        return dateFormatter.string(from: date)
    }
}

