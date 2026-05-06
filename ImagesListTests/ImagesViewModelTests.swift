//
//  ImagesViewModelTests.swift
//  ImagesListTests
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import Testing
import Foundation
import Combine
@testable import ImagesList

// MARK: - Mock Service

final class MockImageService: ImageServiceProtocol {

    var pagesToReturn: [[ImageItem]] = []
    var errorToThrow: Error?
    private var callCount = 0

    func fetchPage(_ page: Int) async throws -> [ImageItem] {
        if let error = errorToThrow { throw error }
        defer { callCount += 1 }
        guard callCount < pagesToReturn.count else { return [] }
        return pagesToReturn[callCount]
    }
}

// MARK: - Mock ImageLoader

final class MockImageLoader: ImageLoaderProtocol {
    func load(_ url: URL) async -> Data? { nil }
}

// MARK: - Helpers

private func makeItems(count: Int, authorPrefix: String = "Author") -> [ImageItem] {
    (0..<count).map {
        ImageItem(id: "\(authorPrefix)\($0)", author: "\(authorPrefix) \($0)", width: 100, height: 100)
    }
}

@MainActor
private func makeVM(service: ImageServiceProtocol) -> ImagesViewModel {
    ImagesViewModel(service: service, imageLoader: MockImageLoader())
}

@MainActor
private func waitUntil(
    _ condition: @MainActor () -> Bool,
    maxIterations: Int = 100
) async {
    for _ in 0..<maxIterations {
        if condition() { return }
        try? await Task.sleep(for: .milliseconds(10))
    }
}

// MARK: - Tests

@Suite("ImagesViewModel")
@MainActor
struct ImagesViewModelTests {

    // MARK: Initial state

    @Test("tablePhotos is empty before loading")
    func initialStateEmpty() {
        let vm = makeVM(service: MockImageService())
        #expect(vm.tablePhotos.isEmpty)
        #expect(vm.pages.isEmpty)
        #expect(!vm.isLoading)
    }

    // MARK: Loading

    @Test("loadInitialPageIfNeeded loads two pages")
    func loadsTwoPages() async {
        let service = MockImageService()
        service.pagesToReturn = [makeItems(count: 10), makeItems(count: 10, authorPrefix: "B")]
        let vm = makeVM(service: service)

        vm.loadInitialPageIfNeeded()
        await waitUntil { vm.pages.count == 2 && !vm.isLoading }

        #expect(vm.pages.count == 2)
        #expect(vm.tablePhotos.count == 10)
    }

    @Test("loadInitialPageIfNeeded is idempotent")
    func loadInitialIdempotent() async {
        let service = MockImageService()
        service.pagesToReturn = [makeItems(count: 10)]
        let vm = makeVM(service: service)

        vm.loadInitialPageIfNeeded()
        await waitUntil { !vm.isLoading && !vm.pages.isEmpty }
        let pagesAfterFirst = vm.pages.count

        vm.loadInitialPageIfNeeded()
        await waitUntil { !vm.isLoading }

        #expect(vm.pages.count == pagesAfterFirst)
    }

    // MARK: Search

    @Test("searchQuery filters tablePhotos")
    func searchFilters() async {
        let service = MockImageService()
        service.pagesToReturn = [[
            ImageItem(id: "1", author: "Alice Smith", width: 100, height: 100),
            ImageItem(id: "2", author: "Bob Jones",  width: 100, height: 100),
            ImageItem(id: "3", author: "Alice Brown", width: 100, height: 100)
        ]]
        let vm = makeVM(service: service)
        vm.loadInitialPageIfNeeded()
        await waitUntil { !vm.isLoading && !vm.tablePhotos.isEmpty }

        vm.updateSearchQuery("Alice")
        await waitUntil { vm.tablePhotos.count == 2 }

        #expect(vm.tablePhotos.count == 2)
        #expect(vm.tablePhotos.allSatisfy { $0.author.contains("Alice") })
    }

    @Test("searchQuery is case-insensitive")
    func searchCaseInsensitive() async {
        let service = MockImageService()
        service.pagesToReturn = [[ImageItem(id: "1", author: "Alice", width: 100, height: 100)]]
        let vm = makeVM(service: service)
        vm.loadInitialPageIfNeeded()
        await waitUntil { !vm.isLoading && !vm.tablePhotos.isEmpty }

        vm.updateSearchQuery("alice")
        await waitUntil { vm.tablePhotos.count == 1 }

        #expect(vm.tablePhotos.count == 1)
    }

    @Test("empty searchQuery shows all photos")
    func emptySearchShowsAll() async {
        let service = MockImageService()
        service.pagesToReturn = [makeItems(count: 5)]
        let vm = makeVM(service: service)
        vm.loadInitialPageIfNeeded()
        await waitUntil { !vm.isLoading && !vm.tablePhotos.isEmpty }

        vm.updateSearchQuery("X")
        await waitUntil { vm.tablePhotos.isEmpty }
        #expect(vm.tablePhotos.isEmpty)

        vm.updateSearchQuery("")
        await waitUntil { vm.tablePhotos.count == 5 }
        #expect(vm.tablePhotos.count == 5)
    }

    // MARK: Carousel page selection

    @Test("selectCarouselPage switches tablePhotos to selected page")
    func selectCarouselPageSwitchesPhotos() async {
        let service = MockImageService()
        let page0 = [ImageItem(id: "p0", author: "Page0", width: 100, height: 100)]
        let page1 = [ImageItem(id: "p1", author: "Page1", width: 100, height: 100)]
        service.pagesToReturn = [page0, page1]
        let vm = makeVM(service: service)

        vm.loadInitialPageIfNeeded()
        await waitUntil { vm.pages.count == 2 && !vm.isLoading }

        vm.selectCarouselPage(1)
        await waitUntil { vm.currentPageIndex == 1 }

        #expect(vm.currentPageIndex == 1)
        #expect(vm.tablePhotos.first?.id == "p1")
    }

    // MARK: Pagination limit

    @Test("maxPagesCount limits pagination")
    func maxPagesLimitsPagination() async {
        let service = MockImageService()
        service.pagesToReturn = Array(repeating: makeItems(count: 10), count: 15)
        let vm = makeVM(service: service)

        vm.loadInitialPageIfNeeded()
        await waitUntil { !vm.isLoading }

        for _ in 0..<12 {
            vm.retry()
            await waitUntil { !vm.isLoading }
        }

        #expect(vm.pages.count <= vm.maxPagesCount)
    }

    // MARK: Error handling

    @Test("loadError is set on service failure")
    func loadErrorOnFailure() async {
        let service = MockImageService()
        service.errorToThrow = ServiceError.httpError(statusCode: 500)
        let vm = makeVM(service: service)

        vm.loadInitialPageIfNeeded()
        await waitUntil { vm.loadError != nil }

        #expect(vm.loadError != nil)
        #expect(vm.pages.isEmpty)
    }

    @Test("retry clears error and reloads")
    func retryClearsErrorAndReloads() async {
        let service = MockImageService()
        service.errorToThrow = ServiceError.httpError(statusCode: 503)
        let vm = makeVM(service: service)

        vm.loadInitialPageIfNeeded()
        await waitUntil { vm.loadError != nil }
        #expect(vm.loadError != nil)

        service.errorToThrow = nil
        service.pagesToReturn = [makeItems(count: 5)]
        vm.retry()
        await waitUntil { !vm.pages.isEmpty }

        #expect(vm.loadError == nil)
        #expect(!vm.pages.isEmpty)
    }
}
