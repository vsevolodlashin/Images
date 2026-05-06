//
//  ImagesAssembly.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import UIKit

struct ImagesAssembly {

    func assembly() -> UINavigationController {
        let imageLoader = ImageLoader()
        let imageService = ImageService()
        let router = ImagesRouter()
        let viewModel = ImagesViewModel(router: router, service: imageService, imageLoader: imageLoader)
        let viewController = ImagesViewController(viewModel: viewModel)
        let navigationController = UINavigationController(rootViewController: viewController)
        router.navigationController = navigationController
        return navigationController
    }

}
