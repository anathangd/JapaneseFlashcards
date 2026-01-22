//
//  CardListView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import Foundation
import SwiftUI
import SwiftData

struct CardListView: View {
    @StateObject var stack: Stack
    @Environment(\.modelContext) private var modelContext
    @State private var showNewCardView = false
    @State private var selectedCard: Card?  // Track the selected card

    var body: some View {
        NavigationStack {
            List {
                ForEach(stack.cards.sorted { $0.dateCreated < $1.dateCreated }) { card in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(card.front)
                                .font(.headline)
                            HStack {
                                Text(card.back)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                    .lineLimit(1)
                            }
//                            Button(action: {
//                                moveCardToLevel1(card: card)
//                                print("card moved to Level 1 stack")
//                            }) {
//                                Text("Move to Level 1 Stack")
//                                    .font(.body)
//                                    .padding(5)
//                                    .background(Color.blue)
//                                    .foregroundColor(.white)
//                                    .cornerRadius(5)
//                            }
                        }
                        Spacer()
                        VStack {
                            Text("\(card.timesSeen)")
                                .font(.subheadline)
                                .foregroundStyle(.gray)
                            Text("level \(card.level)")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    .contentShape(Rectangle())
                    // comment the whole on tap gesture
                    .onTapGesture {
                        selectedCard = card  // Set the selected card
                    }
                }
                .onDelete(perform: deleteCards)
            }
            .navigationTitle("\(stack.name) (cards: \(stack.cards.count))")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showNewCardView = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showNewCardView) {
                NewCardView(stack: stack)
            }
            .sheet(item: $selectedCard) { card in
                EditCardView(card: card)
            }
        }
    }

    private func deleteCards(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(stack.cards[index])
        }
    }
    
    func moveCardToLevel1(card: Card) {
        if let level1Stack = try? modelContext.fetch(FetchDescriptor<Stack>()).first(where: { $0.name == "Level 1" }) {
            // Move each card from the stack to Level 1
            card.level = 1
            card.nextReviewDate = Date() // Reset next review date to now (optional)
            level1Stack.cards.append(card)
            
            // Save changes to Level 0 stack
            modelContext.insert(level1Stack)
            
            // Save the context
            try? modelContext.save()
        }
    }
}
