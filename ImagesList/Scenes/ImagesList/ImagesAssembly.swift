//
//  ImagesAssembly.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import UIKit
import SwiftUI

struct ImagesAssembly {

    func assembly() -> UINavigationController {
        let imageLoader = ImageLoader()
        let imageService = ImageService()
        let router = ImagesRouter()
        let viewModel = ImagesViewModel(service: imageService, imageLoader: imageLoader)
        viewModel.router = router
        let hostingController = UIHostingController(rootView: ImagesView(viewModel: viewModel))
        let navigationController = UINavigationController(rootViewController: hostingController)
        router.navigationController = navigationController
        return navigationController
    }

}
