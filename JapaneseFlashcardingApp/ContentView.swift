//
//  ContentView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query var stacks: [Stack]
    @Query var displayStacksList: [DisplayStacks]
    
    @State private var newStackName = ""
    @State private var navigationPath = NavigationPath()
    @State var showNewStackView = false
    @State private var exportStatusMessage: String? = nil
    @State private var showExportAlert: Bool = false
    @State private var exportData: Data? = nil
    @State private var showFileExporter: Bool = false
    @State private var showFileImporter: Bool = false
    @State private var importStatusMessage: String? = nil
    @State private var showImportAlert: Bool = false
    @State private var sortedDisplayStacks: [Stack] = []

    var color = #colorLiteral(red: 0.7029964328, green: 0.708918035, blue: 0.6965621114, alpha: 1)

    var body: some View {
        NavigationStack {
            ZStack {
                Rectangle()
                    .foregroundStyle(Color(color))
                    .ignoresSafeArea()
                VStack{
                    HStack {
                        Spacer()
                        Button(action: { showNewStackView = true }) {
                            Image(systemName: "plus")
                                .font(.system(size: 24))
                                .padding(.top, 10)
                        }
                    }
                    Spacer()
                }
                .padding()
                VStack {
                    Text("Flashcards")
                        .font(.system(size: 30))
                        .fontWeight(.bold)
                        .padding(.top, 65)
                    Spacer()
                    ScrollView(showsIndicators: false) {
                        VStack {
                            NavigationLink(destination: SRSView()) {
                                Text("SRS Stacks")
                                    .capsuleButtonStyle()
                            }
                            Button {
                                exportBackupJSON()
                            } label: {
                                Text("Export Backup (JSON)")
                                    .capsuleButtonStyle()
                            }
                            Button {
                                showFileImporter = true
                            } label: {
                                Text("Import Backup (JSON)")
                                    .capsuleButtonStyle()
                            }
                            
                            // Display Stack (cached sort)
                            ForEach(sortedDisplayStacks) { stack in
                                NavigationLink(destination: StackView(stack: stack)) {
                                    Text("\(stack.name) (\(stack.cards.count) cards)")
                                        .capsuleButtonStyle()
                                }
                                .contextMenu {
                                    Button(role: .destructive) {
                                        deleteStack(stack)
                                        recomputeSortedDisplayStacks()
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .sheet(isPresented: $showNewStackView, onDismiss: {
                        // Recompute after a new stack is created/edited in the sheet
                        recomputeSortedDisplayStacks()
                    }) {
                        NewStackView()
                    }
                }
                .ignoresSafeArea()
            }
        }
        .onAppear {
            recomputeSortedDisplayStacks()
        }
        .onChange(of: stacks.count) { _, _ in
            recomputeSortedDisplayStacks()
        }
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.json],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                importBackupJSON(from: url)
            case .failure(let error):
                importStatusMessage = "❌ Import failed: \(error.localizedDescription)"
                showImportAlert = true
                print("❌ Import failed: \(error)")
            }
        }
        .fileExporter(
            isPresented: $showFileExporter,
            document: BackupDocument(data: exportData ?? Data()),
            contentType: .json,
            defaultFilename: defaultBackupFilename()
        ) { result in
            switch result {
            case .success(let url):
                exportStatusMessage = "✅ Saved: \(url.lastPathComponent)"
                showExportAlert = true
                print("✅ Backup exported to: \(url)")
            case .failure(let error):
                exportStatusMessage = "❌ Export failed: \(error.localizedDescription)"
                showExportAlert = true
                print("❌ Export failed: \(error)")
            }
        }
        .alert("Export", isPresented: $showExportAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(exportStatusMessage ?? "")
        }
        .alert("Import", isPresented: $showImportAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(importStatusMessage ?? "")
        }
    }

    private func deleteStack(_ stack: Stack) {
        modelContext.delete(stack)
        try? modelContext.save() // Ensure changes persist
        recomputeSortedDisplayStacks()
    }
    
    private func recomputeSortedDisplayStacks() {
        guard let displayStack = displayStacksList.first(where: { $0.name == "Display Stack" }) else {
            sortedDisplayStacks = []
            return
        }

        sortedDisplayStacks = displayStack.stacks.sorted { a, b in
            let aEarliest = a.cards.map(\.dateCreated).min() ?? .distantFuture
            let bEarliest = b.cards.map(\.dateCreated).min() ?? .distantFuture
            if aEarliest != bEarliest { return aEarliest < bEarliest }
            return a.name.localizedStandardCompare(b.name) == .orderedAscending
        }
    }

    private func defaultBackupFilename() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let stamp = formatter.string(from: Date())
        return "FlashcardsBackup_\(stamp)"
    }

    // MARK: - Backup Export (JSON)

    private func exportBackupJSON() {
        do {
            let payload = try currentBackupPayload()

            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            encoder.dateEncodingStrategy = .iso8601

            exportData = try encoder.encode(payload)
            showFileExporter = true
        } catch {
            exportStatusMessage = "❌ Export failed: \(error.localizedDescription)"
            showExportAlert = true
            print("❌ Export failed: \(error)")
        }
    }

    // MARK: - Backup Import (JSON)

    private func importBackupJSON(from url: URL) {
        do {
            // Security-scoped URL access (iOS)
            let needsSecurity = url.startAccessingSecurityScopedResource()
            defer {
                if needsSecurity { url.stopAccessingSecurityScopedResource() }
            }

            let data = try Data(contentsOf: url)

            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601

            let payload = try decoder.decode(BackupPayload.self, from: data)
            let rollbackPayload = try currentBackupPayload()

            do {
                // Replace-import: wipe existing data then restore from selected payload
                try deleteAllExistingData()
                try restore(from: payload)
            } catch {
                print("❌ Import failed, attempting automatic rollback: \(error)")

                do {
                    try deleteAllExistingData()
                    try restore(from: rollbackPayload)
                    recomputeSortedDisplayStacks()
                    importStatusMessage = "❌ Import failed and your previous data was restored."
                    showImportAlert = true
                    return
                } catch {
                    importStatusMessage = "❌ Import failed, and rollback failed: \(error.localizedDescription)"
                    showImportAlert = true
                    print("❌ Rollback also failed: \(error)")
                    return
                }
            }

            recomputeSortedDisplayStacks()

            importStatusMessage = "✅ Imported backup: \(url.lastPathComponent)"
            showImportAlert = true
            print("✅ Import complete")
        } catch {
            importStatusMessage = "❌ Import failed: \(error.localizedDescription)"
            showImportAlert = true
            print("❌ Import failed: \(error)")
        }
    }

    private func deleteAllExistingData() throws {
        // Delete in a stable order
        let displayStacks = try modelContext.fetch(FetchDescriptor<DisplayStacks>())
        displayStacks.forEach { modelContext.delete($0) }

        let levelStacks = try modelContext.fetch(FetchDescriptor<LevelStack>())
        levelStacks.forEach { modelContext.delete($0) }

        let stacks = try modelContext.fetch(FetchDescriptor<Stack>())
        stacks.forEach { modelContext.delete($0) }

        let cards = try modelContext.fetch(FetchDescriptor<Card>())
        cards.forEach { modelContext.delete($0) }

        try modelContext.save()
    }

    private func currentBackupPayload() throws -> BackupPayload {
        let allCards = try modelContext.fetch(FetchDescriptor<Card>())
        let allStacks = try modelContext.fetch(FetchDescriptor<Stack>())
        let allLevelStacks = try modelContext.fetch(FetchDescriptor<LevelStack>())
        let allDisplayStacks = try modelContext.fetch(FetchDescriptor<DisplayStacks>())

        return BackupPayload(
            createdAt: Date(),
            cards: allCards.map { CardDTO(from: $0) },
            stacks: allStacks.map { StackDTO(from: $0) },
            levelStacks: allLevelStacks.map { LevelStackDTO(from: $0) },
            displayStacks: allDisplayStacks.map { DisplayStacksDTO(from: $0) }
        )
    }

    private func restore(from payload: BackupPayload) throws {
        // 1) Create base objects first (no relationships yet)
        var cardByID: [UUID: Card] = [:]
        for dto in payload.cards {
            let card = Card(
                front: dto.front,
                back: dto.back,
                dateCreated: dto.dateCreated,
                timesSeen: dto.timesSeen,
                level: dto.level,
                nextReviewDate: dto.nextReviewDate,
                hiragana: dto.hiragana
            )
            card.id = dto.id
            modelContext.insert(card)
            cardByID[dto.id] = card
        }

        var stackByID: [UUID: Stack] = [:]
        for dto in payload.stacks {
            let stack = Stack(name: dto.name)
            stack.id = dto.id
            stack.lastReviewedDate = dto.lastReviewedDate
            modelContext.insert(stack)
            stackByID[dto.id] = stack
        }

        var levelStackByID: [UUID: LevelStack] = [:]
        for dto in payload.levelStacks {
            let levelStack = LevelStack(level: dto.level)
            levelStack.id = dto.id
            levelStack.lastReviewedDate = dto.lastReviewedDate
            modelContext.insert(levelStack)
            levelStackByID[dto.id] = levelStack
        }

        var displayByName: [String: DisplayStacks] = [:]
        for dto in payload.displayStacks {
            let display = DisplayStacks(name: dto.name, stacks: [])
            modelContext.insert(display)
            displayByName[dto.name] = display
        }

        // 2) Rebuild relationships
        for dto in payload.stacks {
            guard let stack = stackByID[dto.id] else { continue }
            stack.cards = dto.cardIDs.compactMap { cardByID[$0] }
        }

        for dto in payload.levelStacks {
            guard let levelStack = levelStackByID[dto.id] else { continue }
            levelStack.stacks = dto.stackIDs.compactMap { stackByID[$0] }
        }

        for dto in payload.displayStacks {
            guard let display = displayByName[dto.name] else { continue }
            display.stacks = dto.stackIDs.compactMap { stackByID[$0] }
        }

        try modelContext.save()
    }
}

//#Preview {
//    ContentView()
//        .modelContainer(for: Stack.self, inMemory: true)
//}

// MARK: - Backup DTOs

private struct BackupPayload: Codable {
    var schemaVersion: Int = 1
    var createdAt: Date
    var cards: [CardDTO]
    var stacks: [StackDTO]
    var levelStacks: [LevelStackDTO]
    var displayStacks: [DisplayStacksDTO]
}

private struct CardDTO: Codable {
    var id: UUID
    var front: String
    var back: String
    var dateCreated: Date
    var timesSeen: Int
    var level: Int
    var nextReviewDate: Date
    var hiragana: String?

    // Relationship by ID only (many-to-many)
    var stackIDs: [UUID]

    init(from card: Card) {
        self.id = card.id
        self.front = card.front
        self.back = card.back
        self.dateCreated = card.dateCreated
        self.timesSeen = card.timesSeen
        self.level = card.level
        self.nextReviewDate = card.nextReviewDate
        self.hiragana = card.hiragana
        self.stackIDs = card.stacks.map { $0.id }
    }
}

private struct StackDTO: Codable {
    var id: UUID
    var name: String
    var lastReviewedDate: Date?

    // Relationship by ID only
    var cardIDs: [UUID]

    init(from stack: Stack) {
        self.id = stack.id
        self.name = stack.name
        self.lastReviewedDate = stack.lastReviewedDate
        self.cardIDs = stack.cards.map { $0.id }
    }
}

private struct LevelStackDTO: Codable {
    var id: UUID
    var level: Int
    var lastReviewedDate: Date?

    // Relationship by ID only
    var stackIDs: [UUID]

    init(from levelStack: LevelStack) {
        self.id = levelStack.id
        self.level = levelStack.level
        self.lastReviewedDate = levelStack.lastReviewedDate
        self.stackIDs = levelStack.stacks.map { $0.id }
    }
}

private struct DisplayStacksDTO: Codable {
    var name: String
    var stackIDs: [UUID]

    init(from displayStacks: DisplayStacks) {
        self.name = displayStacks.name
        self.stackIDs = displayStacks.stacks.map { $0.id }
    }
}

private struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        self.data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
