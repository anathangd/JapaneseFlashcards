//
//  DisplayStacks.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-03.
//

import Foundation
import SwiftData

@Model
class DisplayStacks {
    var name: String
    @Relationship var stacks: [Stack]  // This is implicitly a SwiftData relationship

    init(name: String, stacks: [Stack] = []) {
        self.name = name
        self.stacks = stacks
    }
}
