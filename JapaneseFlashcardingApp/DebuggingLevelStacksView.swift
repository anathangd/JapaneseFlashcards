//
//  DebuggingLevelStacksView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-06.
//

import SwiftUI
import SwiftData

struct DebuggingLevelStacksView: View {
    @Query var stacks: [Stack]
    @Query var levelStacks: [LevelStack]  // Query to fetch all LevelStack objects
    @Query var allCards: [Card]

    var body: some View {
        NavigationView {
            List {
                if let level0Stack {
                    stackRow(for: level0Stack, title: "Level 0 cards")
                }

                if let level1Stack {
                    stackRow(for: level1Stack, title: "Level 1 cards")
                }

                Section("All Level Stacks") {
                    ForEach(levelStacks.sorted(by: { $0.level < $1.level }), id: \.id) { levelStack in
                        VStack(alignment: .leading) {
                            Text("Level \(levelStack.level)")
                                .font(.headline)

                            Text("Number of Stacks: \(levelStack.stacks.count)")
                                .font(.subheadline)
                                .foregroundColor(.gray)

                            Text("Total Cards in This Level: \(cardsInLevelStack(levelStack))")
                                .font(.subheadline)
                                .foregroundColor(.purple)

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
                }

                VStack(alignment: .leading) {
                    Text("Level 8 cards")
                        .font(.headline)

                    Text("\(level8Cards.count) cards")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.vertical, 5)

                Section("Totals") {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Cards in listed stacks: \(listedCardsCount)")
                            .font(.subheadline)
                        Text("All existing cards: \(allCards.count)")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                    .padding(.vertical, 5)
                }
            }
            .navigationTitle("All Level Stacks")
        }
    }

    private var level0Stack: Stack? {
        stacks.first(where: { $0.name == "Level 0" })
    }

    private var level1Stack: Stack? {
        stacks.first(where: { $0.name == "Level 1" })
    }

    private var level8Cards: [Card] {
        allCards.filter { $0.level == 8 }
    }

    private var listedCardsCount: Int {
        let level0Count = level0Stack?.cards.count ?? 0
        let level1Count = level1Stack?.cards.count ?? 0
        let allLevelStackCards = levelStacks.reduce(0) { total, levelStack in
            total + cardsInLevelStack(levelStack)
        }

        return level0Count + level1Count + allLevelStackCards + level8Cards.count
    }

    private func cardsInLevelStack(_ levelStack: LevelStack) -> Int {
        levelStack.stacks.reduce(0) { $0 + $1.cards.count }
    }

    @ViewBuilder
    private func stackRow(for stack: Stack, title: String) -> some View {
        NavigationLink(destination: StackView(stack: stack)) {
            VStack(alignment: .leading) {
                Text(title)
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
