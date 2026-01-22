//
//  EditCardView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-06.
//

import Foundation
import SwiftUI

struct EditCardView: View {
    @Bindable var card: Card
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State var hiraganaText: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Front")) {
                    TextField("Enter front content", text: $card.front)
                }
                Section(header: Text("Hiragana")) {
                    TextField("Enter hiragana", text: $hiraganaText)
                }
                Section(header: Text("Back")) {
                    TextEditor(text: $card.back)
                        .frame(height: 450, alignment: .topLeading)
                }
            }
            .navigationTitle("Edit Card")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        card.hiragana = hiraganaText.isEmpty ? nil : hiraganaText
                        try? modelContext.save()
                        dismiss()
                    }
                    .onAppear {
                        hiraganaText = card.hiragana ?? ""
                    }
                }
            }
            
        }
//        Button("Save Changes") {
//            card.hiragana = hiraganaText.isEmpty ? nil : hiraganaText
//            try? modelContext.save()
//            dismiss()
//        }
//        .buttonStyle(.borderedProminent)
//        .onAppear {
//            hiraganaText = card.hiragana ?? ""
//        }
    }
}
