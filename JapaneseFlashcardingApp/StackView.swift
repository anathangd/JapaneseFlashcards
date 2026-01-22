//
//  StackView.swift
//  JapaneseFlashcardingApp
//
//  Created by Nathan Davis on 2025-03-02.
//

import SwiftUI

struct StackView: View {
    var stack: Stack
    var color = #colorLiteral(red: 0.7029964328, green: 0.708918035, blue: 0.6965621114, alpha: 1)
    var body: some View {
        ZStack {
            Rectangle()
                .foregroundStyle(Color(color))
                .ignoresSafeArea()
            VStack {
                Text(stack.name)
                    .font(.system(size: 44))
                    .fontWeight(.bold)
                Spacer()
                
                NavigationLink(destination: ReviewView(stack: stack)) {
                    Text("Review")
                        .capsuleButtonStyle()
                }
                
                NavigationLink(destination: CardListView(stack: stack)) {
                    Text("List")
                        .capsuleButtonStyle()
                }
                
                //            Button(action: {}, label: {
                //                NavigationLink("Review", destination: ReviewView(stack: stack)).padding(20)
                //            })
                //            .background(.black)
                //            .foregroundStyle(.white)
                //            .clipShape(Capsule())
                //            .padding(10)
                //
                //            Button(action: {}, label: {
                //                NavigationLink("List", destination: CardListView(stack: stack)).padding(20)
                //            })
                //            .background(.black)
                //            .foregroundStyle(.white)
                //            .clipShape(Capsule())
                //            .padding(10)
                
                Spacer()
            }
        }
    }
}

//#Preview {
//    StackView()
//}
