//
//  Card.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import Foundation
import SwiftData

@Model
class Card: Identifiable {
    var id: UUID = UUID()
    @Attribute var front: String
    @Attribute var back: String
    @Attribute var dateCreated: Date
    @Attribute var timesSeen: Int
    @Attribute var level: Int
    @Attribute var nextReviewDate: Date
    @Attribute var hiragana: String?
    @Relationship(inverse: \Stack.cards)
    var stacks: [Stack] = [] // Many-to-many relationship

    init(front: String, back: String, dateCreated: Date = Date(), timesSeen: Int = 0, level: Int = 0, nextReviewDate: Date = Date(), hiragana: String? = nil) {
        self.front = front
        self.back = back
        self.dateCreated = dateCreated
        self.timesSeen = timesSeen
        self.level = level
        self.nextReviewDate = nextReviewDate
        self.hiragana = hiragana
    }
}
