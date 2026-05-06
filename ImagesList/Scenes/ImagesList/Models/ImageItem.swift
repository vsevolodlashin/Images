//
//  ImageItem.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import Foundation

struct ImageItem: Codable, Identifiable {
    let id: String
    let author: String
    let width: Int
    let height: Int

    func thumbURL(width: Int = 400, height: Int = 300) -> URL? {
        URL(string: "https://picsum.photos/id/\(id)/\(width)/\(height)")
    }
}
