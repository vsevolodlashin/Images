//
//  ImageLoader.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import Foundation

protocol ImageLoaderProtocol {

    func load(_ url: URL) async -> Data?

}

actor ImageLoader: ImageLoaderProtocol {

    private let session: URLSession
    private let cache: NSCache<NSURL, NSData> = {
        let cache = NSCache<NSURL, NSData>()
        cache.countLimit = 200
        return cache
    }()

    private var inFlight: [URL: Task<Data?, Never>] = [:]

    init(session: URLSession = .shared) {
        self.session = session
    }

    func load(_ url: URL) async -> Data? {
        let key = url as NSURL

        if let cached = cache.object(forKey: key) {
            return cached as Data
        }

        if let existing = inFlight[url] {
            return await existing.value
        }

        let task = Task<Data?, Never> {
            do {
                let (data, response) = try await session.data(from: url)

                guard
                    let http = response as? HTTPURLResponse,
                    (200..<300).contains(http.statusCode)
                else { return nil }

                cache.setObject(data as NSData, forKey: key)
                return data
            } catch {
                return nil
            }
        }

        inFlight[url] = task
        let data = await task.value
        inFlight[url] = nil
        return data
    }
}
