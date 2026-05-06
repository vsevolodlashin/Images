//
//  ImagesViewModel.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import Foundation
import Observation

@Observable
@MainActor
final class ImagesViewModel {

    // MARK: - View State

    struct ViewState {
        var pages: [[ImageItem]] = []
        var currentPageIndex: Int = 0
        var isLoading: Bool = false
        var loadError: Error? = nil
        var tablePhotos: [ImageItem] = []
        var carouselImages: [Int: Data] = [:]
        var listImages: [String: Data] = [:]
        var searchQuery: String = ""
    }

    private(set) var state = ViewState()

    var searchQuery: String {
        get { state.searchQuery }
        set {
            state.searchQuery = newValue
            searchDebounceTask?.cancel()
            searchDebounceTask = Task { [weak self] in
                try? await Task.sleep(for: .milliseconds(300))
                guard !Task.isCancelled else { return }
                self?.updateTablePhotos()
            }
        }
    }

    // MARK: - Non-observable dependencies

    @ObservationIgnored let maxPagesCount = 10
    @ObservationIgnored private let initialPagesToLoad = 2
    @ObservationIgnored var router: ImagesRouterProtocol?
    @ObservationIgnored private var nextAPIPage = 1
    @ObservationIgnored private var searchDebounceTask: Task<Void, Never>?
    @ObservationIgnored private let service: ImageServiceProtocol
    @ObservationIgnored private let imageLoader: ImageLoaderProtocol

    init(service: ImageServiceProtocol, imageLoader: ImageLoaderProtocol) {
        self.service = service
        self.imageLoader = imageLoader
    }

    @discardableResult
    func carouselImage(forPage index: Int) async -> Data? {
        if let cached = state.carouselImages[index] { return cached }
        guard index < state.pages.count, let photo = state.pages[index].first else { return nil }
        guard let url = photo.thumbURL(width: 800, height: 400) else { return nil }
        let data = await imageLoader.load(url)
        if let data { state.carouselImages[index] = data }
        return data
    }

    @discardableResult
    func listImage(for photo: ImageItem) async -> Data? {
        if let cached = state.listImages[photo.id] { return cached }
        guard let url = photo.thumbURL(width: 112, height: 112) else { return nil }
        let data = await imageLoader.load(url)
        if let data { state.listImages[photo.id] = data }
        return data
    }

    func showStatistics() {
        router?.showStatistics(
            pageNumber: state.currentPageIndex + 1,
            photos: state.tablePhotos
        )
    }

    func loadInitialPageIfNeeded() {
        guard state.pages.isEmpty else { return }
        Task {
            for _ in 0..<initialPagesToLoad {
                await loadNextBatch()
            }
        }
    }

    func selectCarouselPage(_ index: Int) {
        guard index != state.currentPageIndex else { return }
        state.currentPageIndex = index
        updateTablePhotos()
        Task { await loadNextBatch() }
    }

    func retry() {
        Task { await loadNextBatch() }
    }

    private func updateTablePhotos() {
        guard !state.pages.isEmpty else {
            state.tablePhotos = []
            return
        }
        let pagePhotos = state.pages[min(state.currentPageIndex, state.pages.count - 1)]
        if state.searchQuery.isEmpty {
            state.tablePhotos = pagePhotos
        } else {
            state.tablePhotos = pagePhotos.filter { $0.author.localizedCaseInsensitiveContains(state.searchQuery) }
        }
    }

    private func loadNextBatch() async {
        guard !state.isLoading else { return }
        state.isLoading = true
        state.loadError = nil

        do {
            guard state.pages.count < maxPagesCount else { state.isLoading = false; return }
            let items = try await service.fetchPage(nextAPIPage)
            guard !items.isEmpty else { state.isLoading = false; return }
            state.pages.append(items)
            nextAPIPage += 1
            updateTablePhotos()
        } catch {
            state.loadError = error
        }

        state.isLoading = false
    }
}
