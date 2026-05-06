//
//  StatisticsAssembly.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import UIKit
import SwiftUI

struct StatisticsAssembly {

    func assembly(pageNumber: Int, photos: [ImageItem]) -> UIViewController {
        let viewModel = StatisticsViewModel(pageNumber: pageNumber, photos: photos)
        let vc = UIHostingController(rootView: StatisticsView(viewModel: viewModel))
        return vc
    }
}
