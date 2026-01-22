//
//  NewStackView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import SwiftUI

import SwiftUI
import SwiftData

struct NewStackView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var stackName = ""

    var body: some View {
        NavigationStack {
            VStack {
                Text("Create New Stack")
                    .font(.title)
                    .fontWeight(.bold)
                    .padding()

                TextField("Enter stack name", text: $stackName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                    .autocapitalization(.words)

                Button(action: saveStack) {
                    Text("Save")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(stackName.isEmpty ? Color.gray : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding()
                .disabled(stackName.isEmpty)

                Spacer()
            }
            .padding()
            .navigationTitle("New Stack")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func saveStack() {
        guard !stackName.isEmpty else { return }
        
        let newStack = Stack(name: stackName)
        modelContext.insert(newStack)
        
        let fetchRequest = FetchDescriptor<DisplayStacks>()
        let displayStacks: DisplayStacks
        
        if let existingDisplayStacks = try? modelContext.fetch(fetchRequest).first(where: { $0.name == "Display Stack" }) {
            displayStacks = existingDisplayStacks
        } else {
            let newDisplayStack = DisplayStacks(name: "Display Stack")
            modelContext.insert(newDisplayStack)
            displayStacks = newDisplayStack
            // modelContext.insert(displayStacks)
        }
        displayStacks.stacks.append(newStack)
        do {
            try modelContext.save()  // 💾 Ensure it saves
            print("✅ modelContext Saved!")
        } catch {
            print("❌ Error saving: \(error.localizedDescription)")
        }

        dismiss()  // Close the view after saving
    }
}
