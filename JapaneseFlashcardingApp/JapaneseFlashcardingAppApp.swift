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
    @State private var modelContainerResult = Self.openModelContainer()

    private static func openModelContainer() -> Result<ModelContainer, Error> {
        let schema = Schema([Card.self, Stack.self, DisplayStacks.self, LevelStack.self]) // Make sure all models are listed here
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            return .success(container)
        } catch {
            print("Flashcard store failed to open: \(String(reflecting: error)); \((error as NSError).userInfo)")
            return .failure(error)
        }
    }

    var body: some Scene {
        WindowGroup {
            switch modelContainerResult {
            case .success(let sharedModelContainer):
                ContentView()
                    .onAppear {
                        initializeDefaultDataIfNeeded(in: sharedModelContainer)
                    }
                    .modelContainer(sharedModelContainer)
            case .failure(let error):
                StartupErrorView(error: error) {
                    modelContainerResult = Self.openModelContainer()
                }
            }
        }
    }

    private func initializeDefaultDataIfNeeded(in modelContainer: ModelContainer) {
        createMasterStackIfNeeded(in: modelContainer)
        createDisplayStacksIfNeeded(in: modelContainer)
        createLevel0StackIfNeeded(in: modelContainer)
        createLevel1StackIfNeeded(in: modelContainer)
        createLevel2StackIfNeeded(in: modelContainer)
        createLevel3StackIfNeeded(in: modelContainer)
        createLevel4StackIfNeeded(in: modelContainer)
        createLevel5StackIfNeeded(in: modelContainer)
        createLevel6StackIfNeeded(in: modelContainer)
        createLevel7StackIfNeeded(in: modelContainer)
        createBurnedStackIfNeeded(in: modelContainer)
    }
    
    func createMasterStackIfNeeded(in modelContainer: ModelContainer) {
        let fetchRequest = FetchDescriptor<Stack>()
        let existingStacks = (try? modelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Master Stack", create one
        if !existingStacks.contains(where: { $0.name == "Master Stack" }) {
            let masterStack = Stack(name: "Master Stack")
            modelContainer.mainContext.insert(masterStack)
            try? modelContainer.mainContext.save()
        }
    }
    
    func createLevel0StackIfNeeded(in modelContainer: ModelContainer) {
        let fetchRequest = FetchDescriptor<Stack>()
        let existingStacks = (try? modelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 0", create one
        if !existingStacks.contains(where: { $0.name == "Level 0" }) {
            let level0Stack = Stack(name: "Level 0")
            modelContainer.mainContext.insert(level0Stack)
            try? modelContainer.mainContext.save()
        }
    }
    
    func createLevel1StackIfNeeded(in modelContainer: ModelContainer) {
        let fetchRequest = FetchDescriptor<Stack>()
        let existingStacks = (try? modelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 1", create one
        if !existingStacks.contains(where: { $0.name == "Level 1" }) {
            let level1Stack = Stack(name: "Level 1")
            modelContainer.mainContext.insert(level1Stack)
            try? modelContainer.mainContext.save()
        }
    }
    
    // 2 is a LevelStack, not a regular Stack
    func createLevel2StackIfNeeded(in modelContainer: ModelContainer) {
        let fetchRequest = FetchDescriptor<LevelStack>()
        let existingStacks = (try? modelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 2 Stack", create one
        if !existingStacks.contains(where: { $0.level == 2 }) {
            let level2Stack = LevelStack(level: 2)
            modelContainer.mainContext.insert(level2Stack)
            try? modelContainer.mainContext.save()
        }
    }
    
    //3
    func createLevel3StackIfNeeded(in modelContainer: ModelContainer) {
        let fetchRequest = FetchDescriptor<LevelStack>()
        let existingStacks = (try? modelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 3 Stack", create one
        if !existingStacks.contains(where: { $0.level == 3 }) {
            let level3Stack = LevelStack(level: 3)
            modelContainer.mainContext.insert(level3Stack)
            try? modelContainer.mainContext.save()
        }
    }
    
    //4
    func createLevel4StackIfNeeded(in modelContainer: ModelContainer) {
        let fetchRequest = FetchDescriptor<LevelStack>()
        let existingStacks = (try? modelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 4 Stack", create one
        if !existingStacks.contains(where: { $0.level == 4 }) {
            let level4Stack = LevelStack(level: 4)
            modelContainer.mainContext.insert(level4Stack)
            try? modelContainer.mainContext.save()
        }
    }
    
    //5
    func createLevel5StackIfNeeded(in modelContainer: ModelContainer) {
        let fetchRequest = FetchDescriptor<LevelStack>()
        let existingStacks = (try? modelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 5 Stack", create one
        if !existingStacks.contains(where: { $0.level == 5 }) {
            let level5Stack = LevelStack(level: 5)
            modelContainer.mainContext.insert(level5Stack)
            try? modelContainer.mainContext.save()
        }
    }
    
    //6
    func createLevel6StackIfNeeded(in modelContainer: ModelContainer) {
        let fetchRequest = FetchDescriptor<LevelStack>()
        let existingStacks = (try? modelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 6 Stack", create one
        if !existingStacks.contains(where: { $0.level == 6 }) {
            let level6Stack = LevelStack(level: 6)
            modelContainer.mainContext.insert(level6Stack)
            try? modelContainer.mainContext.save()
        }
    }
    
    //7
    func createLevel7StackIfNeeded(in modelContainer: ModelContainer) {
        let fetchRequest = FetchDescriptor<LevelStack>()
        let existingStacks = (try? modelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Level 7 Stack", create one
        if !existingStacks.contains(where: { $0.level == 7 }) {
            let level7Stack = LevelStack(level: 7)
            modelContainer.mainContext.insert(level7Stack)
            try? modelContainer.mainContext.save()
        }
    }
    
    func createBurnedStackIfNeeded(in modelContainer: ModelContainer) {
        let fetchRequest = FetchDescriptor<Stack>()
        let existingStacks = (try? modelContainer.mainContext.fetch(fetchRequest)) ?? []

        // If there is no "Burned Stack", create one
        if !existingStacks.contains(where: { $0.name == "Burned" }) {
            let burnedStack = Stack(name: "Burned")
            modelContainer.mainContext.insert(burnedStack)
            try? modelContainer.mainContext.save()
        }
    }
    
    func createDisplayStacksIfNeeded(in modelContainer: ModelContainer) {
        let fetchRequest = FetchDescriptor<DisplayStacks>()
        let existingDisplayStacks = (try? modelContainer.mainContext.fetch(fetchRequest)) ?? []
        
        // If there is no "Display Stack", create one
        if !existingDisplayStacks.contains(where: { $0.name == "Display Stack"}) {
            let displayStack = DisplayStacks(name: "Display Stack")
            modelContainer.mainContext.insert(displayStack)
            try? modelContainer.mainContext.save()
        }
    }
}

private struct StartupErrorView: View {
    let error: Error
    let retry: () -> Void

    private var errorDetails: String {
        let nsError = error as NSError
        return "\(String(reflecting: error))\n\(nsError.domain) (\(nsError.code))\n\(nsError.userInfo)"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Unable to open your flashcard data")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                Text("Your existing data has not been deleted. Unlock your device and try again. Do not delete the app before saving a copy of its data.")
                    .multilineTextAlignment(.center)
                Button(action: retry) {
                    Label("Try Again", systemImage: "arrow.clockwise")
                }
                ShareLink(item: errorDetails) {
                    Label("Share Error Details", systemImage: "square.and.arrow.up")
                }
                Text(errorDetails)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .textSelection(.enabled)
                    .padding(.top, 8)
            }
            .padding(24)
        }
    }
}
