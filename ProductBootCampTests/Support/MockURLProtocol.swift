//
//  MockURLProtocol.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//


import Foundation

final class MockURLProtocol: URLProtocol {
    enum Stub {
        case http(status: Int, body: Data)
        case nonHTTP
        case failure(URLError)
        case hang
    }

    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var stub = Stub.hang
        private var recorded: [URLRequest] = []
        private var onStart: (@Sendable () -> Void)?

        var requests: [URLRequest] { lock.withLock { recorded } }

        func reset(_ newStub: Stub, onStart newOnStart: (@Sendable () -> Void)? = nil) {
            lock.withLock {
                stub = newStub
                onStart = newOnStart
                recorded = []
            }
        }

        func record(_ request: URLRequest) -> (Stub, (@Sendable () -> Void)?) {
            lock.withLock {
                recorded.append(request)
                return (stub, onStart)
            }
        }
    }

    static let state = State()

    static func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        return URLSession(configuration: configuration)
    }

    override static func canInit(with request: URLRequest) -> Bool { true }
    override static func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let (stub, onStart) = Self.state.record(request)
        onStart?()
        guard let url = request.url else { return }

        switch stub {
        case let .http(status, body):
            guard let response = HTTPURLResponse(
                url: url, statusCode: status, httpVersion: nil, headerFields: nil
            ) else { return }
            finish(response, body)
        case .nonHTTP:
            finish(URLResponse(url: url, mimeType: nil, expectedContentLength: 0, textEncodingName: nil), Data())
        case .failure(let error):
            client?.urlProtocol(self, didFailWithError: error)
        case .hang:
            break
        }
    }

    private func finish(_ response: URLResponse, _ body: Data) {
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: body)
        client?.urlProtocolDidFinishLoading(self)
    }
}
