//
//  ImageServiceTests.swift
//  ImagesListTests
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import Testing
import Foundation
@testable import ImagesList

@Suite("ImageService", .serialized)
struct ImageServiceTests {

    @Test("fetchPage returns decoded items on 200")
    func fetchPageSuccess() async throws {
        defer { MockURLProtocol.requestHandler = nil }
        let items = [
            ImageItem(id: "1", author: "Alice", width: 100, height: 200),
            ImageItem(id: "2", author: "Bob", width: 300, height: 400)
        ]
        let data = try JSONEncoder().encode(items)

        MockURLProtocol.requestHandler = { _ in
            (makeHTTPResponse(statusCode: 200), data)
        }

        let result = try await makeTestService().fetchPage(1)
        #expect(result.count == 2)
        #expect(result[0].author == "Alice")
        #expect(result[1].id == "2")
    }

    @Test("fetchPage throws httpError on 404")
    func fetchPageHTTPError() async throws {
        defer { MockURLProtocol.requestHandler = nil }
        MockURLProtocol.requestHandler = { _ in
            (makeHTTPResponse(statusCode: 404), Data())
        }

        await #expect(throws: ServiceError.self) {
            _ = try await makeTestService().fetchPage(1)
        }
    }

    @Test("fetchPage throws decodingError on invalid JSON")
    func fetchPageDecodingError() async throws {
        defer { MockURLProtocol.requestHandler = nil }
        MockURLProtocol.requestHandler = { _ in
            (makeHTTPResponse(statusCode: 200), Data("not json".utf8))
        }

        await #expect(throws: ServiceError.self) {
            _ = try await makeTestService().fetchPage(1)
        }
    }

    @Test("fetchPage throws httpError on 500")
    func fetchPageServerError() async throws {
        defer { MockURLProtocol.requestHandler = nil }
        MockURLProtocol.requestHandler = { _ in
            (makeHTTPResponse(statusCode: 500), Data())
        }

        await #expect(throws: ServiceError.self) {
            _ = try await makeTestService().fetchPage(1)
        }
    }

    // MARK: - Helpers

    private func makeTestService() -> ImageService {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: config)
        return ImageService(session: session)
    }

    private func makeHTTPResponse(statusCode: Int) -> HTTPURLResponse {
        HTTPURLResponse(
            url: URL(string: "https://picsum.photos")!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
    }

}
