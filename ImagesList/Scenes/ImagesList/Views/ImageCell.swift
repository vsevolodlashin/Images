//
//  ImageCell.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import UIKit

final class ImageCell: UITableViewCell {

    static let reuseID = "PhotoCell"

    private(set) var currentPhotoID: String?

    private let card: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(named: "CardBackground")
        view.layer.cornerRadius = 12
        view.clipsToBounds = true
        return view
    }()

    private let thumbImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        imageView.backgroundColor = UIColor(named: "ThumbBackground")
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        label.textColor = .label
        label.numberOfLines = 1
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 13, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        return label
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .none

        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        textStack.translatesAutoresizingMaskIntoConstraints = false
        textStack.axis = .vertical
        textStack.spacing = 2
        textStack.alignment = .leading

        card.addSubview(thumbImageView)
        card.addSubview(textStack)
        contentView.addSubview(card)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 5),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -5),

            thumbImageView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 8),
            thumbImageView.topAnchor.constraint(equalTo: card.topAnchor, constant: 8),
            thumbImageView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -8),
            thumbImageView.widthAnchor.constraint(equalTo: thumbImageView.heightAnchor),
            thumbImageView.heightAnchor.constraint(equalToConstant: 56),

            textStack.leadingAnchor.constraint(equalTo: thumbImageView.trailingAnchor, constant: 12),
            textStack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
            textStack.centerYAnchor.constraint(equalTo: card.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func prepareForReuse() {
        super.prepareForReuse()
        currentPhotoID = nil
        thumbImageView.image = nil
        titleLabel.text = nil
        subtitleLabel.text = nil
    }

    func configure(with photo: ImageItem, imageData: Data?) {
        currentPhotoID = photo.id
        titleLabel.text = photo.author
        subtitleLabel.text = "\(photo.width) × \(photo.height)"
        thumbImageView.image = imageData.flatMap { UIImage(data: $0) }
    }
}
