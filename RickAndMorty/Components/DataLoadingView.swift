//
//  DataLoadingView.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/10/26.
//

import SwiftUI

struct DataLoadingView: View {
    var body: some View {
        ProgressView()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color("AppBackground"))
    }
}

#Preview {
    DataLoadingView()
}
