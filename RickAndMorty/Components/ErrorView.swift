//
//  ErrorView.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/10/26.
//

import SwiftUI

import SwiftUI

struct ErrorView: View {
    let message: String
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "exclamationmark")
                .font(.largeTitle)
                .foregroundStyle(.red)

            Text(message)
                .font(.footnote.bold())

            Button {
                retryAction()
            } label: {
                Text("Try again")
                    .font(.subheadline.bold())
                    .padding(8)
                    .foregroundStyle(.white)
                    .background(.blue, in: Capsule())
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color("AppBackground"))
    }
}
#Preview {
    ErrorView(message: "Error message.") {}
}
