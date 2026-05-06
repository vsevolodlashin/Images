//
//  ImagesViewModel.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import Foundation
import Combine

@MainActor
final class ImagesViewModel {

    let maxPagesCount = 10

    private let router: ImagesRouterProtocol?
    private let initialPagesToLoad = 2

    // MARK: - Private subjects

    private let carouselIndexSelected = PassthroughSubject<Int, Never>()
    private let searchQuerySubject = CurrentValueSubject<String, Never>("")
    private let retrySubject = PassthroughSubject<Void, Never>()

    @Published private(set) var pages: [[ImageItem]] = []
    @Published private(set) var currentPageIndex: Int = 0
    @Published private(set) var tablePhotos: [ImageItem] = []
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var loadError: Error? = nil

    private var nextAPIPage = 1
    private var cancellables = Set<AnyCancellable>()
    private let service: ImageServiceProtocol
    private let imageLoader: ImageLoaderProtocol

    init(
        router: ImagesRouterProtocol? = nil,
        service: ImageServiceProtocol,
        imageLoader: ImageLoaderProtocol
    ) {
        self.router = router
        self.service = service
        self.imageLoader = imageLoader
        bindInputs()
    }

    func carouselImage(forPage index: Int) async -> Data? {
        guard index < pages.count, let photo = pages[index].first else { return nil }
        guard let url = photo.thumbURL(width: 800, height: 400) else { return nil }
        return await imageLoader.load(url)
    }

    func listImage(for photo: ImageItem) async -> Data? {
        guard let url = photo.thumbURL(width: 112, height: 112) else { return nil }
        return await imageLoader.load(url)
    }

    // MARK: - Intents

    func updateSearchQuery(_ query: String) {
        searchQuerySubject.send(query)
    }

    func selectCarouselPage(_ index: Int) {
        carouselIndexSelected.send(index)
    }

    func retry() {
        retrySubject.send(())
    }

    func showStatistics() {
        router?.showStatistics(
            pageNumber: currentPageIndex + 1,
            photos: tablePhotos
        )
    }

    func loadInitialPageIfNeeded() {
        guard pages.isEmpty else { return }
        Task {
            for _ in 0..<initialPagesToLoad {
                await loadNextBatch()
            }
        }
    }

    private func bindInputs() {
        let debouncedQuery = searchQuerySubject
            .removeDuplicates()
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .prepend(searchQuerySubject.value)
            .eraseToAnyPublisher()

        Publishers.CombineLatest3($pages, $currentPageIndex, debouncedQuery)
            .map { pages, index, query -> [ImageItem] in
                guard !pages.isEmpty else { return [] }
                let pagePhotos = pages[min(index, pages.count - 1)]
                guard !query.isEmpty else { return pagePhotos }
                return pagePhotos.filter { $0.author.localizedCaseInsensitiveContains(query) }
            }
            .assign(to: &$tablePhotos)

        carouselIndexSelected
            .removeDuplicates()
            .sink { [weak self] index in
                guard let self else { return }
                currentPageIndex = index
                Task { await self.loadNextBatch() }
            }
            .store(in: &cancellables)

        retrySubject
            .sink { [weak self] in Task { await self?.loadNextBatch() } }
            .store(in: &cancellables)
    }

    private func loadNextBatch() async {
        guard !isLoading, pages.count < maxPagesCount else { return }
        isLoading = true
        loadError = nil

        do {
            let items = try await service.fetchPage(nextAPIPage)
            if !items.isEmpty {
                pages.append(items)
                nextAPIPage += 1
            }
        } catch {
            loadError = error
        }

        isLoading = false
    }

}
