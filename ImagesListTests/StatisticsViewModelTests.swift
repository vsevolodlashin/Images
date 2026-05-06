//
//  StatisticsViewModelTests.swift
//  ImagesListTests
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import Testing
@testable import ImagesList

@Suite("StatisticsViewModel")
struct StatisticsViewModelTests {

    // MARK: - Helpers

    private func makeVM(authors: [String]) -> StatisticsViewModel {
        let photos = authors.enumerated().map { index, author in
            ImageItem(id: "\(index)", author: author, width: 100, height: 100)
        }
        return StatisticsViewModel(pageNumber: 1, photos: photos)
    }

    // MARK: - topCharacters

    @Test("returns empty array for empty photos")
    func emptyPhotos() {
        let vm = StatisticsViewModel(pageNumber: 1, photos: [])
        #expect(vm.topCharacters(count: 3).isEmpty)
    }

    @Test("returns correct top character")
    func singleAuthor() {
        // "aab" → a:2, b:1 → top 1 is 'a'
        let vm = makeVM(authors: ["aab"])
        let top = vm.topCharacters(count: 1)
        #expect(top.count == 1)
        #expect(top[0].0 == "a")
        #expect(top[0].1 == 2)
    }

    @Test("counts are case-insensitive")
    func caseInsensitive() {
        // "AaBb" → a:2, b:2
        let vm = makeVM(authors: ["AaBb"])
        let top = vm.topCharacters(count: 2)
        let chars = Set(top.map { $0.0 })
        #expect(chars == Set(["a", "b"]))
        #expect(top.allSatisfy { $0.1 == 2 })
    }

    @Test("ignores non-letter characters")
    func ignoresNonLetters() {
        // "a1 !b" → a:1, b:1; digits, spaces and punctuation are skipped
        let vm = makeVM(authors: ["a1 !b"])
        let top = vm.topCharacters(count: 3)
        #expect(top.count == 2)
        #expect(top.allSatisfy { $0.1 == 1 })
    }

    @Test("aggregates characters across multiple authors")
    func multipleAuthors() {
        // "ab" + "ac" → a:2, b:1, c:1
        let vm = makeVM(authors: ["ab", "ac"])
        let top = vm.topCharacters(count: 1)
        #expect(top[0].0 == "a")
        #expect(top[0].1 == 2)
    }

    @Test("count parameter limits result size")
    func countLimitsResults() {
        // "abcde" → 5 distinct letters, but we request top 3
        let vm = makeVM(authors: ["abcde"])
        #expect(vm.topCharacters(count: 3).count == 3)
    }

    @Test("count larger than distinct letters returns all")
    func countLargerThanAlphabet() {
        // Only 2 distinct letters; requesting 5 should return 2
        let vm = makeVM(authors: ["ab"])
        #expect(vm.topCharacters(count: 5).count == 2)
    }

    @Test("results are sorted descending by frequency")
    func sortedDescending() {
        // "aaab" → a:3, b:1
        let vm = makeVM(authors: ["aaab"])
        let top = vm.topCharacters(count: 2)
        #expect(top[0].1 >= top[1].1)
    }

    @Test("pageNumber is stored correctly")
    func pageNumberStored() {
        let vm = StatisticsViewModel(pageNumber: 5, photos: [])
        #expect(vm.pageNumber == 5)
    }

    @Test("photos are stored correctly")
    func photosStored() {
        let photos = [ImageItem(id: "1", author: "Alice", width: 100, height: 100)]
        let vm = StatisticsViewModel(pageNumber: 1, photos: photos)
        #expect(vm.photos.count == 1)
        #expect(vm.photos[0].author == "Alice")
    }
}
