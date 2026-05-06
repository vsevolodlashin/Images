//
//  StatisticsViewController.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import UIKit

final class StatisticsViewController: UIViewController {

    private let viewModel: StatisticsViewModel

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let countLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let charsHeaderLabel: UILabel = {
        let label = UILabel()
        label.text = "Top 3 characters"
        label.font = .systemFont(ofSize: 15, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let charsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 6
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

    init(pageNumber: Int, photos: [ImageItem]) {
        self.viewModel = StatisticsViewModel(pageNumber: pageNumber, photos: photos)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupLayout()
        populate()
    }

    private func setupLayout() {
        let stack = UIStackView(arrangedSubviews: [titleLabel, countLabel, charsHeaderLabel, charsStackView])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.setCustomSpacing(4, after: titleLabel)
        stack.setCustomSpacing(20, after: countLabel)

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
    }

    private func populate() {
        titleLabel.text = "Page \(viewModel.pageNumber) statistics"
        countLabel.text = "\(viewModel.photos.count) items"

        let top3 = viewModel.topCharacters(count: 3)
        charsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        if top3.isEmpty {
            charsStackView.addArrangedSubview(makeCharLabel(text: "No data"))
        } else {
            for (char, count) in top3 {
                charsStackView.addArrangedSubview(makeCharLabel(text: "\(char) = \(count)"))
            }
        }
    }

    private func makeCharLabel(text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .monospacedSystemFont(ofSize: 15, weight: .regular)
        label.textColor = .label
        return label
    }
}
