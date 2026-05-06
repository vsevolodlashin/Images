//
//  ImagesView.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import SwiftUI

struct ImagesView: View {

    @State private var viewModel: ImagesViewModel

    private let carouselHeight: CGFloat = 200

    init(viewModel: ImagesViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                    carouselSection

                    Section(header: searchBar) {
                        listSection
                    }
                }
            }
            .scrollDismissesKeyboard(.immediately)

            // FAB button
            Button(action: { viewModel.showStatistics() }) {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.blue)
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
            }
            .padding(.trailing, 16)
            .padding(.bottom, 16)

            // Loading indicator
            if viewModel.state.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.clear)
                    .allowsHitTesting(false)
            }
        }
        .onAppear { viewModel.loadInitialPageIfNeeded() }
        .alert("Error", isPresented: Binding(
            get: { viewModel.state.loadError != nil },
            set: { _ in }
        ), presenting: viewModel.state.loadError) { _ in
            Button("Retry") { viewModel.retry() }
            Button("Cancel", role: .cancel) { }
        } message: { error in
            Text(error.localizedDescription)
        }

    }

    // MARK: - Carousel

    private var carouselSection: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                let spacing: CGFloat = 12
                let pageWidth = geo.size.width
                ScrollView(.horizontal) {
                    HStack(spacing: spacing) {
                        ForEach(viewModel.state.pages.indices, id: \.self) { index in
                            CarouselItemView(imageData: viewModel.state.carouselImages[index])
                                .frame(width: pageWidth, height: carouselHeight)
                                .task(id: index) {
                                    await viewModel.carouselImage(forPage: index)
                                }
                                .scrollTransition(.interactive, axis: .horizontal) { view, phase in
                                    view.opacity(phase.isIdentity ? 1 : 0.7)
                                }
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: Binding(
                    get: { viewModel.state.currentPageIndex as Int? },
                    set: { if let i = $0 { viewModel.selectCarouselPage(i) } }
                ))
                .scrollIndicators(.hidden)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 16)
            }
            .frame(height: carouselHeight)
            .padding(.top, 12)
            .padding(.bottom, 4)

            // Page control dots
            HStack(spacing: 6) {
                ForEach(0..<viewModel.maxPagesCount, id: \.self) { i in
                    Circle()
                        .fill(i == viewModel.state.currentPageIndex
                              ? Color.blue
                              : Color.secondary.opacity(0.4))
                        .frame(width: 7, height: 7)
                }
            }
            .frame(height: 28)
            .animation(.easeInOut(duration: 0.2), value: viewModel.state.currentPageIndex)
        }
    }

    // MARK: - List

    private var listSection: some View {
        ForEach(viewModel.state.tablePhotos) { photo in
            ImageRowView(photo: photo, imageData: viewModel.state.listImages[photo.id])
                .task(id: photo.id) {
                    await viewModel.listImage(for: photo)
                }
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
                .frame(width: 16, height: 16)

            TextField("Search", text: $viewModel.searchQuery)
                .font(.system(size: 15))
                .submitLabel(.search)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
        .background(Color(UIColor.secondarySystemFill))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .background(Color(UIColor.systemBackground))
    }
}
