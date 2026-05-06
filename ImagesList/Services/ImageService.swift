//
//  ImageService.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import Foundation

protocol ImageServiceProtocol {

    func fetchPage(_ page: Int) async throws -> [ImageItem]

}

final class ImageService: ImageServiceProtocol {

    private let session: URLSession
    private let baseURL = "https://picsum.photos/v2/list"

    init(session: URLSession? = nil) {
        if let session {
            self.session = session
        } else {
            let config = URLSessionConfiguration.default
            config.timeoutIntervalForRequest = 30
            self.session = URLSession(configuration: config)
        }
    }

    func fetchPage(_ page: Int) async throws -> [ImageItem] {
        guard var components = URLComponents(string: baseURL) else { throw ServiceError.badURL }
        components.queryItems = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "limit", value: "10")
        ]

        guard let url = components.url else { throw ServiceError.badURL }

        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ServiceError.httpError(statusCode: -1)
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw ServiceError.httpError(statusCode: httpResponse.statusCode)
        }

        do {
            return try JSONDecoder().decode([ImageItem].self, from: data)
        } catch {
            throw ServiceError.decodingError(error)
        }
    }
}
