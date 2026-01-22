//
//  LevelStack.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import Foundation
import SwiftData

@Model
class LevelStack: Identifiable {
    var id: UUID = UUID()
    var level: Int
    var lastReviewedDate: Date?  // Track the last review date for the level stack
    @Relationship(deleteRule: .nullify)
    var stacks: [Stack] = []

    init(level: Int) {
        self.level = level
    }
}
