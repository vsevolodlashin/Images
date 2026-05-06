//
//  ImagesViewController.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import UIKit
import Combine

final class ImagesViewController: UIViewController {

    private let carouselHeight: CGFloat = 200
    private let pageControlHeight: CGFloat = 28
    private let searchBarHeight: CGFloat = 52
    private let carouselTopPadding: CGFloat = 12
    private let carouselBottomPadding: CGFloat = 4
    private let viewModel: ImagesViewModel

    private var cancellables = Set<AnyCancellable>()
    private var carouselTasks: [Int: Task<Void, Never>] = [:]
    private var listTasks: [String: Task<Void, Never>] = [:]
    private var diffableDataSource: UITableViewDiffableDataSource<Int, String>?

    private lazy var carouselCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.isPagingEnabled = true
        collectionView.backgroundColor = .clear
        collectionView.register(CarouselCell.self, forCellWithReuseIdentifier: CarouselCell.reuseID)
        collectionView.dataSource = self
        collectionView.delegate = self
        return collectionView
    }()

    private lazy var pageControl: UIPageControl = {
        let pageControl = UIPageControl()
        pageControl.numberOfPages = viewModel.maxPagesCount
        pageControl.currentPage = 0
        pageControl.currentPageIndicatorTintColor = .systemBlue
        pageControl.pageIndicatorTintColor = UIColor.secondaryLabel.withAlphaComponent(0.4)
        pageControl.hidesForSinglePage = false
        return pageControl
    }()

    private lazy var tableHeaderView: UIView = {
        let headerHeight = carouselTopPadding + carouselHeight + carouselBottomPadding + pageControlHeight
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: headerHeight))
        view.backgroundColor = .systemBackground
        view.addSubview(carouselCollectionView)
        view.addSubview(pageControl)
        return view
    }()

    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.register(ImageCell.self, forCellReuseIdentifier: ImageCell.reuseID)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 88
        tableView.sectionHeaderTopPadding = 0
        tableView.separatorStyle = .none
        tableView.keyboardDismissMode = .onDrag
        tableView.backgroundColor = .systemBackground
        return tableView
    }()

    private lazy var searchBarContainer: UIView = {
        let container = UIView()
        container.backgroundColor = .systemBackground

        let backgroundView = UIView()
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        backgroundView.backgroundColor = UIColor.secondarySystemFill
        backgroundView.layer.cornerRadius = 12
        backgroundView.clipsToBounds = true

        let icon = UIImageView(image: UIImage(systemName: "magnifyingglass"))
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.tintColor = .secondaryLabel
        icon.contentMode = .scaleAspectFit

        let textField = UITextField()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.placeholder = "Search"
        textField.font = .systemFont(ofSize: 15)
        textField.borderStyle = .none
        textField.backgroundColor = .clear
        textField.delegate = self
        textField.addTarget(self, action: #selector(searchTextChanged(_:)), for: .editingChanged)

        backgroundView.addSubview(icon)
        backgroundView.addSubview(textField)
        container.addSubview(backgroundView)

        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: container.topAnchor, constant: 6),
            backgroundView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            backgroundView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            backgroundView.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -6),
            backgroundView.heightAnchor.constraint(equalToConstant: 40),

            icon.leadingAnchor.constraint(equalTo: backgroundView.leadingAnchor, constant: 10),
            icon.centerYAnchor.constraint(equalTo: backgroundView.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 16),
            icon.heightAnchor.constraint(equalToConstant: 16),

            textField.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 6),
            textField.trailingAnchor.constraint(equalTo: backgroundView.trailingAnchor, constant: -10),
            textField.centerYAnchor.constraint(equalTo: backgroundView.centerYAnchor)
        ])

        return container
    }()

    private lazy var fabButton: UIButton = {
        var configuration = UIButton.Configuration.filled()
        let config = UIImage.SymbolConfiguration(pointSize: 17, weight: .medium)
        let ellipsis = UIImage(systemName: "ellipsis", withConfiguration: config)!
        let size = CGSize(width: ellipsis.size.height, height: ellipsis.size.width)
        let renderer = UIGraphicsImageRenderer(size: size)
        let rotated = renderer.image { ctx in
            ctx.cgContext.translateBy(x: size.width / 2, y: size.height / 2)
            ctx.cgContext.rotate(by: .pi / 2)
            ellipsis.draw(in: CGRect(
                x: -ellipsis.size.width / 2,
                y: -ellipsis.size.height / 2,
                width: ellipsis.size.width,
                height: ellipsis.size.height
            ))
        }
        configuration.image = rotated.withRenderingMode(.alwaysTemplate)
        configuration.baseBackgroundColor = .systemBlue
        configuration.baseForegroundColor = .white
        configuration.cornerStyle = .capsule
        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.2
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8
        button.addTarget(self, action: #selector(fabTapped), for: .touchUpInside)
        return button
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()

    init(viewModel: ImagesViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupLayout()
        setupDiffableDataSource()
        bindViewModel()
        viewModel.loadInitialPageIfNeeded()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutHeaderSubviews()
        updateCarouselItemSize()
    }

    deinit {
        carouselTasks.values.forEach { $0.cancel() }
        listTasks.values.forEach { $0.cancel() }
    }

    private func setupDiffableDataSource() {
        diffableDataSource = UITableViewDiffableDataSource(tableView: tableView) { [weak self] tv, indexPath, photoID in
            guard
                let self,
                let cell = tv.dequeueReusableCell(withIdentifier: ImageCell.reuseID, for: indexPath) as? ImageCell
            else {
                return UITableViewCell()
            }

            guard let photo = viewModel.tablePhotos.first(where: { $0.id == photoID }) else { return cell }
            cell.configure(with: photo, imageData: nil)
            listTasks[photo.id]?.cancel()
            listTasks[photo.id] = Task { [weak self, weak cell] in
                let data = await self?.viewModel.listImage(for: photo)
                guard !Task.isCancelled, cell?.currentPhotoID == photo.id else { return }
                cell?.configure(with: photo, imageData: data)
            }
            return cell
        }
    }

    private func applySnapshot(_ photos: [ImageItem], animated: Bool = true) {
        let newIDs = Set(photos.map(\.id))
        let staleIDs = listTasks.keys.filter { !newIDs.contains($0) }
        staleIDs.forEach { listTasks.removeValue(forKey: $0)?.cancel() }

        var snapshot = NSDiffableDataSourceSnapshot<Int, String>()
        snapshot.appendSections([0])
        snapshot.appendItems(photos.map(\.id), toSection: 0)
        diffableDataSource?.apply(snapshot, animatingDifferences: animated)
    }

    private func setupLayout() {
        tableView.tableHeaderView = tableHeaderView

        view.addSubview(tableView)
        view.addSubview(fabButton)

        view.addSubview(activityIndicator)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            fabButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            fabButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            fabButton.widthAnchor.constraint(equalToConstant: 56),
            fabButton.heightAnchor.constraint(equalToConstant: 56),

            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func layoutHeaderSubviews() {
        let width = tableView.bounds.width
        guard width > 0 else { return }

        let headerHeight = carouselTopPadding + carouselHeight + carouselBottomPadding + pageControlHeight

        if tableHeaderView.frame.width != width {
            tableHeaderView.frame = CGRect(x: 0, y: 0, width: width, height: headerHeight)
            tableView.tableHeaderView = tableHeaderView
        }

        carouselCollectionView.frame = CGRect(x: 0, y: carouselTopPadding, width: width, height: carouselHeight)

        let pcWidth: CGFloat = 200
        pageControl.frame = CGRect(
            x: (width - pcWidth) / 2,
            y: carouselTopPadding + carouselHeight + carouselBottomPadding,
            width: pcWidth,
            height: pageControlHeight
        )
        pageControl.setNeedsDisplay()
    }

    private func updateCarouselItemSize() {
        let size = carouselCollectionView.bounds.size
        guard
            size.width > 0,
            size.height > 0,
            let layout = carouselCollectionView.collectionViewLayout as? UICollectionViewFlowLayout
        else { return }

        guard layout.itemSize != size else { return }
        layout.itemSize = size
        layout.invalidateLayout()
    }

    private func bindViewModel() {
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] loading in
                loading ? self?.activityIndicator.startAnimating()
                        : self?.activityIndicator.stopAnimating()
            }
            .store(in: &cancellables)

        viewModel.$pages
            .receive(on: DispatchQueue.main)
            .scan((old: [[ImageItem]](), new: [[ImageItem]]())) { acc, new in (old: acc.new, new: new) }
            .sink { [weak self] old, new in
                guard let self, new.count > old.count else { return }
                let savedOffset = carouselCollectionView.contentOffset
                UIView.performWithoutAnimation {
                    let paths = (old.count..<new.count).map { IndexPath(item: $0, section: 0) }
                    self.carouselCollectionView.insertItems(at: paths)
                    self.carouselCollectionView.contentOffset = savedOffset
                }

            }
            .store(in: &cancellables)

        viewModel.$tablePhotos
            .receive(on: DispatchQueue.main)
            .sink { [weak self] photos in self?.applySnapshot(photos) }
            .store(in: &cancellables)

        viewModel.$currentPageIndex
            .receive(on: DispatchQueue.main)
            .sink { [weak self] index in
                guard let self else { return }
                if pageControl.currentPage != index {
                    pageControl.currentPage = index
                }
            }
            .store(in: &cancellables)

        viewModel.$loadError
            .receive(on: DispatchQueue.main)
            .compactMap { $0 }
            .sink { [weak self] error in self?.showError(error) }
            .store(in: &cancellables)
    }

    @objc private func searchTextChanged(_ tf: UITextField) {
        viewModel.updateSearchQuery(tf.text ?? "")
    }

    @objc private func fabTapped() {
        viewModel.showStatistics()
    }

    private func showError(_ error: Error) {
        let alert = UIAlertController(title: "Error", message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.viewModel.retry()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
}

extension ImagesViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ cv: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.pages.count
    }

    func collectionView(_ cv: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = cv.dequeueReusableCell(withReuseIdentifier: CarouselCell.reuseID, for: indexPath) as? CarouselCell else {
            return UICollectionViewCell()
        }

        let page = indexPath.item
        cell.configure(with: nil)
        carouselTasks[page]?.cancel()
        carouselTasks[page] = Task { [weak cell] in
            let data = await viewModel.carouselImage(forPage: page)
            guard !Task.isCancelled else { return }
            cell?.configure(with: data)
        }
        return cell
    }

    func collectionView(_ cv: UICollectionView, didEndDisplaying cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        carouselTasks[indexPath.item]?.cancel()
        carouselTasks[indexPath.item] = nil
    }

    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        guard scrollView === carouselCollectionView else { return }
        let w = carouselCollectionView.bounds.width
        guard w > 0 else { return }
        let index = Int((targetContentOffset.pointee.x + w * 0.5) / w)
        viewModel.selectCarouselPage(max(0, min(index, viewModel.pages.count - 1)))
    }
}

extension ImagesViewController: UITableViewDelegate {

    func tableView(_ tv: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        searchBarContainer
    }

    func tableView(_ tv: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        searchBarHeight
    }
}

extension ImagesViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
