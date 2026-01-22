//
//  SRSView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import SwiftUI
import SwiftData

struct SRSView: View {
    @Environment(\.modelContext) private var modelContext
    @Query var stacks: [Stack]
    let fetchRequest = FetchDescriptor<Stack>()
    @State var availableStacks: [LevelStack] = []
    @State var topStackForReview: Stack?
    var color = #colorLiteral(red: 0.7029964328, green: 0.708918035, blue: 0.6965621114, alpha: 1)
    
    var body: some View {
        ZStack {
            Rectangle()
                .foregroundStyle(Color(color))
                .ignoresSafeArea()
            VStack {
                Text("SRS")
                    .font(.system(size: 44))
                    .fontWeight(.bold)
                Spacer()
                
                // Display button for the highest level stack available for review
                if let highestLevelStack = availableStacks.max(by: { $0.level < $1.level }) {
                    let topStack = highestLevelStack.stacks.min { a, b in
                        let aDate = a.cards.map(\.nextReviewDate).min() ?? .distantFuture
                        let bDate = b.cards.map(\.nextReviewDate).min() ?? .distantFuture
                        return aDate < bDate
                    }

                    if let topStack, !topStack.cards.isEmpty {
                        NavigationLink(destination: SRSReviewView(stack: topStack)) {
                            Text("Review Level \(topStack.cards.first?.level ?? 0) (\(topStack.cards.count) cards)")
                                .capsuleButtonStyle()
                        }
                    }
                } else {
                    
                    // Level 1
                    if let existingLevel1Stack = try? modelContext.fetch(fetchRequest).first(where: { $0.name == "Level 1" }) {
                        let level1Stack = existingLevel1Stack
                        if let lastReviewed = level1Stack.lastReviewedDate {
                            // If last reviewed today, go to regular ReviewView
                            if Calendar.current.isDateInToday(lastReviewed) {
                                NavigationLink(destination: ReviewView(stack: level1Stack)) {
                                    Text("Review Level 1 (\(level1Stack.cards.count) cards)")
                                        .capsuleButtonStyle()
                                }
                            } else {
                                // If not reviewed today, go to SRSReviewView
                                NavigationLink(destination: SRSReviewView(stack: level1Stack)) {
                                    Text("Review Level 1 (\(level1Stack.cards.count) cards)")
                                        .capsuleButtonStyle()
                                }
                            }
                        } else {
                            // If never reviewed, treat it as a new stack and go to SRSReviewView
                            NavigationLink(destination: SRSReviewView(stack: level1Stack)) {
                                Text("Review Level 1 (\(level1Stack.cards.count) cards)")
                                    .capsuleButtonStyle()
                            }
                        }
                    }
                }
                
                
                // Level 0
                if let existingLevel0Stack = try? modelContext.fetch(fetchRequest).first(where: { $0.name == "Level 0" }) {
                    let level0Stack = existingLevel0Stack
                    if !level0Stack.cards.isEmpty {
                        NavigationLink(destination: SRSReviewView(stack: level0Stack)) {
                            Text("Review Level 0 (\(level0Stack.cards.count) cards)")
                                .capsuleButtonStyle()
                        }
                        //                    Button(action: {}, label: {
                        //                        NavigationLink("Review Level 0 (\(level0Stack.cards.count) cards)", destination: SRSReviewView(stack: level0Stack)).padding(20)
                        //                    })
                        //                    .background(.black)
                        //                    .foregroundStyle(.white)
                        //                    .clipShape(Capsule())
                        //                    .padding(10)
                    }
                }
                
                Spacer()
                
                NavigationLink(destination: DebuggingStacksView()) {
                    Text("All Stacks")
                        .capsuleButtonStyle()
                }
                
                NavigationLink(destination: DebuggingLevelStacksView()) {
                    Text("All LevelStacks")
                        .capsuleButtonStyle()
                }
            }
            .onAppear {
                for stack in stacks {
                    if stack.cards.isEmpty && !["Level 0", "Level 1", "Burned"].contains(stack.name) {
                        print("deleting \(stack.name)")
                        modelContext.delete(stack)
                    }
                }
                try? modelContext.save()
                fetchAvailableLevelStacks()
            }
        }
    }
    
    // Fetch available LevelStacks that are due for review
    func fetchAvailableLevelStacks() {
        let fetchRequest = FetchDescriptor<LevelStack>()
        
        // Fetch all LevelStacks and filter for those that are due for review
        availableStacks = (try? modelContext.fetch(fetchRequest))?.filter { levelStack in
            // Check if the stack has been reviewed today
            guard let lastReviewed = levelStack.lastReviewedDate else {
                // If it has never been reviewed, we need to check if any card is due for review
                return levelStack.stacks.contains { stack in
                    // Ensure the first card is due for review
                    if let firstCard = stack.cards.first {
                        let calendar = Calendar.current
                        let today = calendar.startOfDay(for: Date()) // Get today's date with time set to 00:00
                        let reviewDate = calendar.startOfDay(for: firstCard.nextReviewDate) // Strip time from review date

                        
                        return reviewDate <= today // Only consider if the card is due for review
                    }
                    return false
                }
            }
            
            // If the stack has been reviewed today, skip it
            if Calendar.current.isDateInToday(lastReviewed) {
                return false
            }
            
            // Now check if any card in the stack is due for review
            return levelStack.stacks.contains { stack in
                // Ensure the first card is due for review before considering the stack available
                if let firstCard = stack.cards.first {
                    let calendar = Calendar.current
                    let today = calendar.startOfDay(for: Date()) // Get today's date with time set to 00:00
                    let reviewDate = calendar.startOfDay(for: firstCard.nextReviewDate) // Strip time from review date
                    
                    // Unwrap lastReviewedDate and ensure it wasn’t reviewed today
                    if let lastReviewed = levelStack.lastReviewedDate {
                        return reviewDate <= today && calendar.startOfDay(for: lastReviewed) < today
                    } else {
                        // Never reviewed before
                        return reviewDate <= today
                    }
                    // return reviewDate <= today // Only consider if the card is due for review
                }
                return false
            }
        } ?? []
    }
}

//#Preview {
//    SRSView()
//}
