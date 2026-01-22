//
//  DebuggingLevelStacksView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-06.
//

import SwiftUI
import SwiftData

struct DebuggingLevelStacksView: View {
    @Environment(\.modelContext) private var modelContext
    @Query var levelStacks: [LevelStack]  // Query to fetch all LevelStack objects

    var body: some View {
        NavigationView {
            List(levelStacks.sorted(by: { $0.level < $1.level }), id: \.id) { levelStack in
                VStack(alignment: .leading) {
                    Text("Level \(levelStack.level)")  // Display name of the LevelStack
                        .font(.headline)
                    
                    Text("Number of Stacks: \(levelStack.stacks.count)")  // Display number of stacks inside the LevelStack
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    // Count all cards in all stacks
                    let totalCards = levelStack.stacks.reduce(0) { $0 + $1.cards.count }
                    Text("Total Cards in This Level: \(totalCards)")
                        .font(.subheadline)
                        .foregroundColor(.purple)
                    
                    // Earliest next review date across ALL cards in this level (stable regardless of relationship ordering)
                    let nextReviewDate = levelStack.stacks
                        .flatMap { $0.cards }
                        .map(\.nextReviewDate)
                        .min()

                    if let nextReviewDate {
                        Text("Next Review: \(formattedDate(nextReviewDate))")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    } else {
                        Text("No cards in this level")
                            .font(.subheadline)
                            .foregroundColor(.red)
                    }
                }
                .padding(.vertical, 5)
            }
            .navigationTitle("All Level Stacks")
        }
    }

    // Helper function to format the review date
    func formattedDate(_ date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short
        dateFormatter.timeStyle = .short
        return dateFormatter.string(from: date)
    }
}

#Preview {
    DebuggingLevelStacksView()
}
