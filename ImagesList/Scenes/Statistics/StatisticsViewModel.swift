//
//  StatisticsViewModel.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import Foundation

final class StatisticsViewModel: Identifiable {

    let pageNumber: Int
    let photos: [ImageItem]

    init(pageNumber: Int, photos: [ImageItem]) {
        self.pageNumber = pageNumber
        self.photos = photos
    }

    // Returns the top `count` most frequent letters across all author names on the page.
    //
    // Complexity:
    //   Let N = total number of characters across all author strings.
    //   Let K = number of distinct letters (bounded by alphabet size, at most 26 for Latin).
    //
    //   Time:  O(N + K log K)
    //     - O(N)       — single pass over every character to build the frequency dictionary.
    //     - O(K log K) — sorting the dictionary by frequency (K ≤ 26, so effectively O(1)).
    //   Space: O(K) — the frequency dictionary holds at most K entries.
    func topCharacters(count: Int) -> [(Character, Int)] {
        var freq: [Character: Int] = [:]
        for photo in photos {
            for ch in photo.author.lowercased() where ch.isLetter {
                freq[ch, default: 0] += 1
            }
        }
        return freq.sorted { $0.value > $1.value }.prefix(count).map { ($0.key, $0.value) }
    }
}
