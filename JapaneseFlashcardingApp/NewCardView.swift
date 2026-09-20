//
//  NewCardView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import Foundation
import SwiftUI
import SwiftData
#if canImport(UIKit)
import UIKit
#endif

private func capitalizedIfFirstIsLowercaseASCII(_ text: String) -> String {
    guard let first = text.first, ("a"..."z").contains(first) else {
        return text
    }

    var updated = text
    updated.replaceSubrange(updated.startIndex...updated.startIndex, with: String(first).uppercased())
    return updated
}

#if canImport(UIKit)
private final class PasteAwareTextView: UITextView {
    var onTextPasted: ((String, NSRange) -> Void)?

    override func paste(_ sender: Any?) {
        guard let pastedText = UIPasteboard.general.string else {
            super.paste(sender)
            return
        }

        onTextPasted?(pastedText, selectedRange)
    }
}

private struct PasteOnlyCapitalizingTextEditor: UIViewRepresentable {
    @Binding var text: String

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: PasteOnlyCapitalizingTextEditor
        var pendingSelection: NSRange?

        init(parent: PasteOnlyCapitalizingTextEditor) {
            self.parent = parent
        }

        func textViewDidChange(_ textView: UITextView) {
            if parent.text != textView.text {
                parent.text = textView.text
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> PasteAwareTextView {
        let textView = PasteAwareTextView()
        textView.delegate = context.coordinator
        textView.font = UIFont.preferredFont(forTextStyle: .body)
        textView.isScrollEnabled = true
        textView.backgroundColor = .clear

        textView.onTextPasted = { pastedText, selectedRange in
            let replacement = capitalizedIfFirstIsLowercaseASCII(pastedText)
            let current = textView.text as NSString
            let updated = current.replacingCharacters(in: selectedRange, with: replacement)
            let nextLocation = selectedRange.location + (replacement as NSString).length

            textView.text = updated
            textView.selectedRange = NSRange(location: nextLocation, length: 0)
            context.coordinator.pendingSelection = textView.selectedRange

            if text != updated {
                text = updated
            }
        }

        return textView
    }

    func updateUIView(_ uiView: PasteAwareTextView, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }

        if let pendingSelection = context.coordinator.pendingSelection {
            uiView.selectedRange = pendingSelection
            context.coordinator.pendingSelection = nil
        }
    }
}
#endif

struct NewCardView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext  // Access SwiftData
    let stack: Stack
    @State private var frontText = ""
    @State private var backText = ""
    @State private var hiraganaText = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Front")) {
                    TextField("Enter front content", text: $frontText)
                }
                Section(header: Text("Hiragana")) {
                    TextField("Enter hiragana (optional)", text: $hiraganaText)
                }
                Section(header: Text("Back")) {
                    #if canImport(UIKit)
                    PasteOnlyCapitalizingTextEditor(text: $backText)
                        .frame(height: 450, alignment: .topLeading)
                    #else
                    TextEditor(text: $backText)
                        .frame(height: 450, alignment: .topLeading)
                    #endif
                }
            }
            .navigationTitle("New Card")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let newCard = Card(front: frontText, back: backText, level: 0, hiragana: hiraganaText)
                        
                        newCard.stacks.append(stack)
                        modelContext.insert(newCard)  // Save the new card
                        
                        stack.cards.append(newCard)
                        modelContext.insert(stack)

                        let fetchRequest = FetchDescriptor<Stack>()
                        let masterStack: Stack
                        let level0Stack: Stack

                        // Try to fetch the Master Stack, if it doesn't exist, create it
                        if let existingMasterStack = try? modelContext.fetch(fetchRequest).first(where: { $0.name == "Master Stack" }) {
                            masterStack = existingMasterStack
                            masterStack.cards.append(newCard)
                            modelContext.insert(masterStack)
                            
                        }

                        // Try to fetch the Level 0 Stack, if it doesn't exist, create it
                        if let existingLevel0Stack = try? modelContext.fetch(fetchRequest).first(where: { $0.name == "Level 0" }) {
                            level0Stack = existingLevel0Stack
                            level0Stack.cards.append(newCard)
                            modelContext.insert(level0Stack)
                        }
                        
                        do {
                            try modelContext.save()  // 💾 Ensure it saves
                            print("✅ modelContext Saved!")
                        } catch {
                            print("❌ Error saving: \(error.localizedDescription)")
                        }
                        dismiss()
                    }
                    .disabled(frontText.isEmpty || backText.isEmpty)
                }
            }
        }
    }
}


//#Preview {
//    NewCardView()
//}
