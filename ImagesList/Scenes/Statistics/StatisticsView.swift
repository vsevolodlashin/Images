//
//  StatisticsView.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import SwiftUI

struct StatisticsView: View {

    let viewModel: StatisticsViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Page \(viewModel.pageNumber) statistics")
                    .font(.system(size: 17, weight: .semibold))

                Text("\(viewModel.photos.count) items")
                    .font(.system(size: 15))
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Top 3 characters")
                    .font(.system(size: 15, weight: .medium))

                let top3 = viewModel.topCharacters(count: 3)
                if top3.isEmpty {
                    Text("No data")
                        .font(.system(size: 15).monospaced())
                } else {
                    ForEach(top3, id: \.0) { char, count in
                        Text("\(String(char)) = \(count)")
                            .font(.system(size: 15).monospaced())
                    }
                }
            }
            .padding(.top, 8)

            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
