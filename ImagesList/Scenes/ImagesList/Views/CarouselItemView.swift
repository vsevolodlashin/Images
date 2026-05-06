//
//  CarouselItemView.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import SwiftUI

struct CarouselItemView: View {

    let imageData: Data?

    var body: some View {
        Group {
            if let imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                Color(UIColor.secondarySystemFill)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
