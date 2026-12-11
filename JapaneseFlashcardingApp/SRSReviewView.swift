//
//  SRSReviewView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import SwiftUI
import SwiftData
import UIKit

private struct ReviewButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.6 : 1)
            .transaction { transaction in
                transaction.animation = nil
                transaction.disablesAnimations = true
            }
    }
}

struct SRSReviewView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    var stack: Stack
    @State var cardsToReview: [Card] = []
    @State var passedCards: [Card] = []
    @State var failedCards: [Card] = []
    @State var showAll = false
    @State private var currentCardIndex: Int = 0
    @State private var sessionStats: (seen: Int, progressed: Int) = (0, 0)
    @State var finished = false
    @State var lastCard = false
    @State var level0Advanced = 0
    @State var debuggingCounter = 0
    @State private var selectedCard: Card?
    
    @State private var frontTextAvailableWidth: CGFloat = 0
    private let frontFontSize: CGFloat = 70
    
    
    // DateFormatter to format the date
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium  // Adjust this to your desired date style
        formatter.timeStyle = .none
        return formatter
    }()
    
    var body: some View {
        ZStack {
            if finished {
                VStack {
                    Text("You did it!!🎉")
                    Text(" ")
                        .padding()
                    if level0Advanced > 0 {
                        Text("\(level0Advanced) cards passed to level 1!")
                    } else {
                        Text("\(passedCards.count) cards passed to the next level!")
                        Text("\(failedCards.count) cards went back to level 1!")
                    }
                }
            } else if cardsToReview.isEmpty {
                Text("No cards to review")
            } else {
                Rectangle()
                    .fill(Color(.systemBackground))
                    .ignoresSafeArea()
                    .onTapGesture {
                        showAll = true
                    }
                VStack {
                    Text("Cards left: \(cardsToReview.count)")
                    VStack {
                        Text(cardsToReview[currentCardIndex].hiragana ?? " ")
                            .foregroundStyle(.primary)
                            .opacity(showAll ? 1 : 0)
                        
                        let front = cardsToReview[currentCardIndex].front
                        let twoLines = shouldUseTwoLines(for: front)
                        
                        Text(front)
                            .font(.system(size: frontFontSize))
                            .foregroundStyle(.primary)
                            .lineLimit(twoLines ? 2 : 1)
                            .minimumScaleFactor(0.3)
                            .allowsTightening(true)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .onLongPressGesture {
                                print("long pressed")
                                guard currentCardIndex < cardsToReview.count else { return }
                                selectedCard = cardsToReview[currentCardIndex]
                            }
                            // Capture the available width for fitting decisions
                            .background(
                                GeometryReader { geo in
                                    Color.clear
                                        .onAppear { frontTextAvailableWidth = geo.size.width }
                                        .onChange(of: geo.size.width) { _, newValue in frontTextAvailableWidth = newValue }
                                }
                            )
                    }
                    .padding()
                    Divider()
                    ScrollView {
                        Text(cardsToReview[currentCardIndex].back)
                            .font(.title2)
                            .foregroundStyle(.primary)
                            .opacity(showAll ? 1 : 0)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .lineLimit(nil)  // Allow infinite lines
                            .padding(.horizontal, 15)
                    }
                    .onTapGesture {
                        showAll = true
                    }
                    Divider()
                    HStack {
                        Text("Times seen: \(cardsToReview[currentCardIndex].timesSeen)")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                        Spacer()
                        Text("\(dateFormatter.string(from: cardsToReview[currentCardIndex].dateCreated))")
                            .padding()
                    }
                    .padding(.bottom, 80)
                }
                VStack {
                    Spacer()
                    HStack {
                        Button { // correct
                            markCorrect()
                        } label: {
                            Image(systemName: "checkmark.circle")
                                .font(.system(size: 50))
                                .foregroundStyle(Color.green)
                                .background(.blue, in: Circle())
                                .padding(20)
                        }
                        Button { // incorrect
                            markIncorrect()
                        } label: {
                            Image(systemName: "x.circle")
                                .font(.system(size: 50))
                                .foregroundStyle(Color.orange)
                                .background(.red, in: Circle())
                                .padding(20)
                        }
                    } // correct and incorrect buttons
                    .buttonStyle(ReviewButtonStyle())
                } // correct and incorrect buttons
            }
        }
        .onAppear() {
            print("This is the SRSReviewView")
            cardsToReview = stack.cards
            lastCard = stack.cards.count == 1
        }
        .sheet(item: $selectedCard) { card in
            EditCardView(card: card)
        }
    }
    
    private func shouldUseTwoLines(for text: String) -> Bool {
        // If we don't know our width yet, be conservative and allow 2 lines.
        guard frontTextAvailableWidth > 0 else { return true }

        // Measure the text's single-line width at the base font size.
        let font = UIFont.systemFont(ofSize: frontFontSize)
        let attrs: [NSAttributedString.Key: Any] = [.font: font]
        let measured = (text as NSString).size(withAttributes: attrs).width

        // If it can fit on ONE line when shrunk down to the minimum scale factor, keep it 1 line.
        // Otherwise, allow 2 lines.
        let minScale: CGFloat = 0.3
        return (measured * minScale) > frontTextAvailableWidth
    }
    
    
    func markCorrect() {
        showAll = false
        guard currentCardIndex < stack.cards.count else { return }
        guard currentCardIndex < cardsToReview.count else { return }
        // let card = stack.cards[currentCardIndex]
        let card = cardsToReview[currentCardIndex]
        var wasLevel0 = false
        
        card.timesSeen += 1
        
        // if it's not level 0, it moves to a different array
        if card.level != 0 {
            passedCards.append(card)
        } else {
            // if it's level 0, add to level 1
            let fetchRequest = FetchDescriptor<Stack>()
            if let level1 = try? modelContext.fetch(fetchRequest).first(where: { $0.name == "Level 1" }) {
                card.level = 1
                card.nextReviewDate = Date() // Reset review date to now
                // modelContext.insert(card) // Save updated card

                // Add the card to the existing level1 stack
                level1.cards.append(card)
                // modelContext.insert(level1)
                // remove from level 0
                
                wasLevel0 = true
                cardsToReview.remove(at: 0)
                if let index = stack.cards.firstIndex(where: { $0.id == card.id }) {
                    print("removing: \(stack.cards[index].front)")
                    stack.cards.remove(at: index)
                    print("stack count: \(stack.cards.count)")
                }
                level0Advanced += 1
                if lastCard {
                    finished = true
                    cardsToReview.removeAll()
                    stack.cards.removeAll()
                    // modelContext.insert(stack)
                    save()
                }
            }
        }
        if !cardsToReview.isEmpty && !wasLevel0 {
            cardsToReview.remove(at: 0)
        }
        if wasLevel0 { wasLevel0 = false }
        // modelContext.insert(stack)
        if lastCard && level0Advanced == 0 && !cardsToReview.contains(where: { $0.level == 0 }) {
            finished = true
            stack.lastReviewedDate = Date()
            print("stack last reviewed date: \(stack.lastReviewedDate?.description ?? "unknown")")
            modelContext.insert(stack)
            handleReviewCompletion()
            
        }
        // lastCard = stack.cards.count == 1
        lastCard = cardsToReview.count == 1
        sessionStats.seen += 1
        save()
        print("The stack count is \(stack.cards.count).")
        print("The cardsToReview count is \(cardsToReview.count).")
    }
    
    func markIncorrect() {
        guard currentCardIndex < stack.cards.count else { return }
        guard currentCardIndex < cardsToReview.count else { return }
        let card = cardsToReview[currentCardIndex]
        card.timesSeen += 1
        sessionStats.seen += 1
        if card.level >= 1 {
            print("card's level is >= 1: level \(card.level)")
            failedCards.append(card)
            cardsToReview.remove(at: 0)
        }
        if card.level == 0 {
            print("card's level is 0")
            cardsToReview.append(card)
            cardsToReview.remove(at: 0)
        }
        showAll = false
        if lastCard && level0Advanced == 0 && !cardsToReview.contains(where: { $0.level == 0 }) {
            finished = true
            stack.lastReviewedDate = Date()
            print("stack last reviewed date: \(stack.lastReviewedDate?.description ?? "unknown")")
            handleReviewCompletion()
        }
        lastCard = cardsToReview.count == 1
    }
    
    func handleReviewCompletion() {
        // Handle the review completion, moving cards to the correct stack levels
        processPassedCards()
        processFailedCards()
        if let parentLevelStack = try? modelContext.fetch(FetchDescriptor<LevelStack>()).first(where: { $0.stacks.contains(stack) }) {
            parentLevelStack.lastReviewedDate = Date()
            modelContext.insert(parentLevelStack) // Ensure the update is registered
        }
        // wasn't working
        if stack.name != "Level 1" && !stack.cards.isEmpty {
            print("removing all from stack")
            stack.cards.removeAll() // remove all the cards from the stack since we're done
        }
        save()
    }
    
    func processPassedCards() {
        print("entering processPassedCards()")
        // Calculate the next level from the first card in the stack (if it exists)
        if (passedCards.first?.level ?? 1 < 7 && !passedCards.isEmpty) {
            let nextLevel = (passedCards.first?.level ?? 1) + 1
            let fetchRequest = FetchDescriptor<LevelStack>()
            
            // Try to fetch the next LevelStack
            if let nextLevelStack = try? modelContext.fetch(fetchRequest).first(where: { $0.level == nextLevel }) {
                // Next LevelStack exists, create a new stack for passed cards and move them to the next level
                let newStack = Stack(name: "Stack Level \(nextLevel)-\(UUID().uuidString)")
                
                // Move passed cards to the new stack and set their next review date
                for card in passedCards {
                    card.level = nextLevel
                    card.nextReviewDate = calculateNextReviewDate(for: nextLevel)
                    newStack.cards.append(card)
                    print("\(card.front) added to \(newStack.name)")
                    // remove from stack (this is for the sake of Level 1 cards)
                    if let index = stack.cards.firstIndex(where: { $0.id == card.id }) {
                        stack.cards.remove(at: index)
                    }
                }
                print("\(newStack.name) has \(newStack.cards.count) cards")
                // Add the new stack to the next level's stack list
                nextLevelStack.stacks.append(newStack)
                modelContext.insert(newStack) // Save the new stack
                modelContext.insert(nextLevelStack)
            }
        } else if passedCards.first?.level ?? 1 == 7 {
            let fetchRequest = FetchDescriptor<Stack>()
            if let burnedStack = try? modelContext.fetch(fetchRequest).first(where: { $0.name == "Burned"}) {
                for card in passedCards {
                    card.level = 8
                    card.nextReviewDate = safeDateByAdding(.year, value: 10) // 10 years later
                    modelContext.insert(card) // Save updated card
                    
                    // Add the card to the existing level1 stack
                    burnedStack.cards.append(card)
                }
                modelContext.insert(burnedStack)
            }
        } else {
            print("something went wrong")
        }
    }
    
    func processFailedCards() {
        // if this stack is not level 1, put cards back in level 1, otherwise they're already in level 1
        if failedCards.first?.level ?? 1 >= 1 {
            let fetchRequest = FetchDescriptor<Stack>()
            if let level1 = try? modelContext.fetch(fetchRequest).first(where: { $0.name == "Level 1" }) {
                for card in failedCards {
                    card.level = 1
                    card.nextReviewDate = Date() // Reset review date to now
                    
                    if let index = stack.cards.firstIndex(where: { $0.id == card.id }) {
                        print("\(card.front) being removed from stack.")
                        stack.cards.remove(at: index)
                        print("stack contains card? \(stack.cards.contains(card))")
                    }
                    // Add the card to the existing level1 stack
                    level1.cards.append(card)
                    print("\(card.front) added to level 1 stack, stack count: \(level1.cards.count)")
                }
            }
        }
    }
    
    func calculateNextReviewDate(for level: Int) -> Date {
        // Calculate the next review date based on the level
        switch level {
        case 1:
            return safeDateByAdding(.day, value: 1) // Next day
        case 2:
            return safeDateByAdding(.day, value: 2) // 2 days later
        case 3:
            return safeDateByAdding(.day, value: 7) // 1 week later
        case 4:
            return safeDateByAdding(.day, value: 14) // 2 weeks later
        case 5:
            return safeDateByAdding(.day, value: 31) // 1 month later
        case 6:
            return safeDateByAdding(.day, value: 93) // 3 months later
        case 7:
            return safeDateByAdding(.day, value: 186) // 6 months later
        default:
            return Date() // Default to now
        }
    }

    private func safeDateByAdding(_ component: Calendar.Component, value: Int, base: Date = Date()) -> Date {
        Calendar.current.date(byAdding: component, value: value, to: base) ?? base
    }
    
    func save() {
        do {
            try modelContext.save()  // 💾 Ensure it saves
            print("✅ modelContext Saved!")
        } catch {
            print("❌ Error saving: \(error.localizedDescription)")
        }
    }
}

//#Preview {
//    SRSReviewView(stack: Stack(name: "some stack"))
//}
