//
//  StackView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import SwiftUI

struct StackView: View {
    var stack: Stack
    var body: some View {
        VStack {
            Text(stack.name)
                .font(.system(size: 44))
                .fontWeight(.bold)
            Spacer()
        
            Button(action: {}, label: {
                NavigationLink("Review", destination: ReviewView(stack: stack)).padding(20)
            })
            
            .background(.black)
            .foregroundStyle(.white)
            .clipShape(Capsule())
            .padding(10)
            
            Button(action: {}, label: {
                NavigationLink("List", destination: CardListView(stack: stack)).padding(20)
            })
            
            .background(.black)
            .foregroundStyle(.white)
            .clipShape(Capsule())
            .padding(10)
        
            Spacer()
        }
    }
}

//#Preview {
//    StackView()
//}
