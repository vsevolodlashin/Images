//
//  StatisticsAssembly.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import UIKit

struct StatisticsAssembly {
    func assembly(pageNumber: Int, photos: [ImageItem]) -> UIViewController {
        let vc = StatisticsViewController(pageNumber: pageNumber, photos: photos)
        return vc
    }
}
