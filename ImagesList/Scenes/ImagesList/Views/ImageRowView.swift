//
//  ImageRowView.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import SwiftUI

struct ImageRowView: View {

    let photo: ImageItem
    let imageData: Data?

    private let cardBackground = Color(UIColor.secondarySystemBackground)
    private let thumbBackground = Color(UIColor.tertiarySystemFill)

    var body: some View {
        HStack(spacing: 12) {
            Group {
                if let imageData, let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                } else {
                    thumbBackground
                }
            }
            .frame(width: 56, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text(photo.author)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text("\(photo.width) × \(photo.height)")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
        .padding(8)
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
        .padding(.vertical, 5)
    }
}
