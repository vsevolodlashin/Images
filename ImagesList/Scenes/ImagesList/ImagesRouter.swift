//
//  ImagesRouter.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import UIKit

protocol ImagesRouterProtocol: AnyObject {
    func showStatistics(pageNumber: Int, photos: [ImageItem])
}

final class ImagesRouter: ImagesRouterProtocol {

    weak var navigationController: UINavigationController?

    func showStatistics(pageNumber: Int, photos: [ImageItem]) {
        let vc = StatisticsAssembly().assembly(pageNumber: pageNumber, photos: photos)
        navigationController?.present(vc, animated: true)
    }
}
