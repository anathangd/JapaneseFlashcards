//
//  ContentView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query var stacks: [Stack]
    @Query var displayStacksList: [DisplayStacks]
    
    @State private var newStackName = ""
    @State private var navigationPath = NavigationPath()
    @State var showNewStackView = false
    
    var color = #colorLiteral(red: 0.7029964328, green: 0.708918035, blue: 0.6965621114, alpha: 1)

    var body: some View {
        NavigationStack {
            ZStack {
                Rectangle()
                    .foregroundStyle(Color(color))
                    .ignoresSafeArea()
                ScrollView {
                    Button(action: {}, label: {
                        NavigationLink("SRS Stacks", destination: SRSView()).padding(20)
                    })
                    .background(.black)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                    .padding(10)

                    // Ensure Display Stack Exists
                    if let displayStack = displayStacksList.first(where: { $0.name == "Display Stack" }) {
                        ForEach(displayStack.stacks) { stack in
                            NavigationLink(destination: StackView(stack: stack)) {
                                Text("\(stack.name) (\(stack.cards.count) cards)")
                                    .padding(20)
                                    .background(.black)
                                    .foregroundStyle(.white)
                                    .clipShape(Capsule())
                                    .padding(10)
                            }
                            .contextMenu {
                                Button(role: .destructive) {
                                    deleteStack(stack)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
                .navigationTitle("Flashcards")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { showNewStackView = true }) {
                            Image(systemName: "plus")
                        }
                    }
                }
                .sheet(isPresented: $showNewStackView) {
                    NewStackView()
                }
            }
        }
    }

    private func deleteStack(_ stack: Stack) {
            modelContext.delete(stack)
            try? modelContext.save() // Ensure changes persist
        }
}

//#Preview {
//    ContentView()
//        .modelContainer(for: Stack.self, inMemory: true)
//}
