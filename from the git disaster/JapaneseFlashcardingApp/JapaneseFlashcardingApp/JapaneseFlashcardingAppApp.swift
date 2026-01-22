//
//  JapaneseFlashcardingAppApp.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import SwiftUI
import SwiftData

@main
struct JapaneseFlashcardingAppApp: App {
    // Create a shared ModelContainer instance
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([Card.self, Stack.self, DisplayStacks.self, LevelStack.self]) // Make sure all models are listed here
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    createMasterStackIfNeeded()
                    createDisplayStacksIfNeeded()
                    createLevel0StackIfNeeded()
                    createLevel1StackIfNeeded()
                    createLevel2StackIfNeeded()
                    createLevel3StackIfNeeded()
                    createLevel4StackIfNeeded()
                    createLevel5StackIfNeeded()
                    createLevel6StackIfNeeded()
                    createLevel7StackIfNeeded()
                    createBurnedStackIfNeeded()
                }
                .modelContainer(sharedModelContainer)  // Pass the ModelContainer here
        }
    }
    
    func createMasterStackIfNeeded() {
        let fetchRequest = FetchDescriptor<Stack>()
        let existingStacks = (try? sharedModelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Master Stack", create one
        if !existingStacks.contains(where: { $0.name == "Master Stack" }) {
            let masterStack = Stack(name: "Master Stack")
            sharedModelContainer.mainContext.insert(masterStack)
            try? sharedModelContainer.mainContext.save()
        }
    }
    
    func createLevel0StackIfNeeded() {
        let fetchRequest = FetchDescriptor<Stack>()
        let existingStacks = (try? sharedModelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 0", create one
        if !existingStacks.contains(where: { $0.name == "Level 0" }) {
            let level0Stack = Stack(name: "Level 0")
            sharedModelContainer.mainContext.insert(level0Stack)
            try? sharedModelContainer.mainContext.save()
        }
    }
    
    func createLevel1StackIfNeeded() {
        let fetchRequest = FetchDescriptor<Stack>()
        let existingStacks = (try? sharedModelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 1", create one
        if !existingStacks.contains(where: { $0.name == "Level 1" }) {
            let level1Stack = Stack(name: "Level 1")
            sharedModelContainer.mainContext.insert(level1Stack)
            try? sharedModelContainer.mainContext.save()
        }
    }
    
    // 2 is a LevelStack, not a regular Stack
    func createLevel2StackIfNeeded() {
        let fetchRequest = FetchDescriptor<LevelStack>()
        let existingStacks = (try? sharedModelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 2 Stack", create one
        if !existingStacks.contains(where: { $0.level == 2 }) {
            let level2Stack = LevelStack(level: 2)
            sharedModelContainer.mainContext.insert(level2Stack)
            try? sharedModelContainer.mainContext.save()
        }
    }
    
    //3
    func createLevel3StackIfNeeded() {
        let fetchRequest = FetchDescriptor<LevelStack>()
        let existingStacks = (try? sharedModelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 3 Stack", create one
        if !existingStacks.contains(where: { $0.level == 3 }) {
            let level3Stack = LevelStack(level: 3)
            sharedModelContainer.mainContext.insert(level3Stack)
            try? sharedModelContainer.mainContext.save()
        }
    }
    
    //4
    func createLevel4StackIfNeeded() {
        let fetchRequest = FetchDescriptor<LevelStack>()
        let existingStacks = (try? sharedModelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 4 Stack", create one
        if !existingStacks.contains(where: { $0.level == 4 }) {
            let level4Stack = LevelStack(level: 4)
            sharedModelContainer.mainContext.insert(level4Stack)
            try? sharedModelContainer.mainContext.save()
        }
    }
    
    //5
    func createLevel5StackIfNeeded() {
        let fetchRequest = FetchDescriptor<LevelStack>()
        let existingStacks = (try? sharedModelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 5 Stack", create one
        if !existingStacks.contains(where: { $0.level == 5 }) {
            let level5Stack = LevelStack(level: 5)
            sharedModelContainer.mainContext.insert(level5Stack)
            try? sharedModelContainer.mainContext.save()
        }
    }
    
    //6
    func createLevel6StackIfNeeded() {
        let fetchRequest = FetchDescriptor<LevelStack>()
        let existingStacks = (try? sharedModelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 6 Stack", create one
        if !existingStacks.contains(where: { $0.level == 6 }) {
            let level6Stack = LevelStack(level: 6)
            sharedModelContainer.mainContext.insert(level6Stack)
            try? sharedModelContainer.mainContext.save()
        }
    }
    
    //7
    func createLevel7StackIfNeeded() {
        let fetchRequest = FetchDescriptor<LevelStack>()
        let existingStacks = (try? sharedModelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 7 Stack", create one
        if !existingStacks.contains(where: { $0.level == 7 }) {
            let level7Stack = LevelStack(level: 7)
            sharedModelContainer.mainContext.insert(level7Stack)
            try? sharedModelContainer.mainContext.save()
        }
    }
    
    func createBurnedStackIfNeeded() {
        let fetchRequest = FetchDescriptor<Stack>()
        let existingStacks = (try? sharedModelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Burned Stack", create one
        if !existingStacks.contains(where: { $0.name == "Burned" }) {
            let burnedStack = Stack(name: "Burned")
            sharedModelContainer.mainContext.insert(burnedStack)
            try? sharedModelContainer.mainContext.save()
        }
    }
    
    func createDisplayStacksIfNeeded() {
        let fetchRequest = FetchDescriptor<DisplayStacks>()
        let existingDisplayStacks = (try? sharedModelContainer.mainContext.fetch(fetchRequest)) ?? []
        
        // If there is no "Display Stack", create one
        if !existingDisplayStacks.contains(where: { $0.name == "Display Stack"}) {
            let displayStack = DisplayStacks(name: "Display Stack")
            sharedModelContainer.mainContext.insert(displayStack)
            try? sharedModelContainer.mainContext.save()
        }
    }
}
