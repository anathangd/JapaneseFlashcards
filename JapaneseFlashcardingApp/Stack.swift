//
//  Stack.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import Foundation
import SwiftData

@Model
class Stack: Identifiable, ObservableObject {
    var id: UUID = UUID()
    var name: String  // The name of the stack
    var lastReviewedDate: Date?  // Track the last review date for the level stack
    @Relationship
    var cards: [Card] = []
    
    init(name: String) {
        self.name = name
    }
    
    // Manually trigger updates if necessary
        func updateCards(_ cards: [Card]) {
            self.cards = cards
            objectWillChange.send()  // Trigger an update
        }
}
