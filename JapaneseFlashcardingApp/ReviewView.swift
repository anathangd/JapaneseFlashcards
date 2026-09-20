//
//  ReviewView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import SwiftUI
import SwiftData
import UIKit

struct ReviewView: View {
    // @Query var cards: [Card]  // Automatically fetches stored data
    var stack: Stack
    // @Environment(\.modelContext) private var modelContext  // Access to SwiftData
    @State var cardsToReview: [Card] = [
        Card(front: "微塵", back: "みじん　particle, atom, not at all, not the slightest"),
        Card(front: "断崖絶壁", back: "だんがいぜっぺき　precipitous cliff, critical situation")
    ]
    @State var passedCards: [Card] = []
    @State var showAll = false
    @State private var currentCardIndex: Int = 0
    @State private var sessionStats: (seen: Int, progressed: Int) = (0, 0)
    @State var finished = false
    @State var lastCard = false
    @State var reverse = false
    @State var cycle5 = false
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
                    Text("You cycled through the cards \(sessionStats.seen) times!")
                        .padding()
                    Button("again") {
                        reset()
                    }
                    .padding()
                    Button(reverse ? "normal" : "reverse") {
                        reverse.toggle()
                        reset()
                    }
                }
            } else if cardsToReview.isEmpty {
                Text("No cards to review")
            } else {
                Rectangle()
                    .fill(Color(.systemBackground))
                    .ignoresSafeArea()
//                    .onTapGesture {
//                        showAll = true
//                    }
                if cardsToReview.count > 5 {
                    VStack {
                        HStack {
                            Spacer()
                            Toggle("", isOn: $cycle5)
                                .padding()
                        }
                        Spacer()
                    }
                }
                VStack {
                    Text("Cards left: \($cardsToReview.count)")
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
                            .opacity(reverse ? (showAll ? 1 : 0) : 1)
                            .onLongPressGesture {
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
                        if reverse {
                            Text(cardsToReview[currentCardIndex].back)
                                .font(.title2)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 15)
                        } else {
                            Text(cardsToReview[currentCardIndex].back)
                                .font(.title2)
                                .foregroundStyle(.primary)
                                .opacity(showAll ? 1 : 0)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .lineLimit(nil)  // Allow infinite lines
                                .padding(.horizontal, 15)
                        }
                    }
                    .onTapGesture {
                        showAll = true
                    }
                    Divider()
                    VStack {
                        Button(reverse ? "normal" : "reverse") {
                            reverse.toggle()
                        }
                        HStack {
                            Text("Times seen: \(cardsToReview[currentCardIndex].timesSeen)")
                                .padding()
                            Spacer()
                            Text("\(dateFormatter.string(from: cardsToReview[currentCardIndex].dateCreated))")
                                .padding()
                        }
                        .padding(.bottom, 80)
                    }
                }
                VStack {
                    Spacer()
                    HStack {
                        Button { //right
                            markCorrect()
                        } label: {
                            Image(systemName: "checkmark.circle")
                                .font(.system(size: 50))
                                .foregroundStyle(Color.green)
                                .background(.blue, in: Circle())
                                .padding(20)
                        }
                        Button { //wrong
                            markIncorrect()
                        } label: {
                            Image(systemName: "x.circle")
                                .font(.system(size: 50))
                                .foregroundStyle(Color.orange)
                                .background(.red, in: Circle())
                                .padding(20)
                        }
                    } // correct and incorrect buttons
                } // correct and incorrect buttons
            }
        }
        .onAppear() {
            print("this is the regular ReviewView")
            cardsToReview = stack.cards
            cardsToReview.shuffle()
            if currentCardIndex + 1 == cardsToReview.count {
                lastCard = true
            }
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
        guard currentCardIndex < cardsToReview.count else { return }
        let card = cardsToReview[currentCardIndex]
        
        // Increment the times seen for the card
        card.timesSeen += 1
        cardsToReview.remove(at: 0)
        passedCards.append(card)
        if cardsToReview.count < 6 {
            cycle5 = false
        }
        if lastCard {
            finished = true
        }
        if currentCardIndex + 1 == cardsToReview.count {
            lastCard = true
        }
        
        sessionStats.seen += 1
    }
    
    func markIncorrect() {
        showAll = false
        if lastCard { return }
        guard currentCardIndex < cardsToReview.count else { return }
        let card = cardsToReview[currentCardIndex]
        
        // Increment the timesSeen of the card
        card.timesSeen += 1
        cardsToReview.remove(at: 0)
        if cycle5 && cardsToReview.count >= 5 {
            cardsToReview.insert(card, at: 4)
        } else {
            cardsToReview.append(card)
        }
        
        sessionStats.seen += 1
    }
    
    func reset() {
        sessionStats.seen = 0
        finished = false
        lastCard = false
        cardsToReview = passedCards
        cardsToReview.shuffle()
        passedCards.removeAll()
    }
}

//#Preview {
//    ReviewView()
//}
