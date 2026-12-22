//
//  NetworkClientTests.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//


import Foundation
@testable import ProductBootCamp
import Testing


@MainActor
@Suite("NetworkClient", .serialized, .timeLimit(.minutes(1)))
struct NetworkClientTests {
    private let client = NetworkClient(session: MockURLProtocol.makeSession())
    
    private func stub(_ status: Int, _ body: Data) {
        MockURLProtocol.state.reset(.http(status: status, body: body))
    }
    
    private func requestError(from endpoint: APIEndpoint = .productDetail(productID: 1)) async -> NetworkError? {
        do {
            _ = try await client.request(ProductDTO.self, from: endpoint)
            Issue.record("Expected the request to throw")
        } catch let error as NetworkError {
            return error
        } catch {
            Issue.record("Expected NetworkError, got \(error)")
        }
        return nil
    }
    
    @Test("Sends one GET with the endpoint URL, no body and no credentials")
    func requestShape() async throws {
        stub(200, try Fixtures.json(["products": [], "total": 0, "skip": 40, "limit": 20]))
        
        _ = try await client.request(ProductResponseDTO.self, from: .products(limit: 20, skip: 40))
        
        let requests = MockURLProtocol.state.requests
        let request = try #require(requests.first)
        #expect(requests.count == 1)
        #expect(request.url?.absoluteString == "https://dummyjson.com/products?limit=20&skip=40")
        #expect(request.httpMethod == "GET")
        #expect(request.httpBody == nil)
        #expect(request.value(forHTTPHeaderField: "Authorization") == nil)
    }
    
    @Test("Decodes a successful response", arguments: [200, 201, 299])
    func success(status: Int) async throws {
        stub(status, try Fixtures.json(try Fixtures.productObject(id: 7)))
        
        let dto = try await client.request(ProductDTO.self, from: .productDetail(productID: 7))
        
        #expect(dto.id == 7)
        #expect(dto.reviews.first?.reviewerName == "Eleanor Collins")
    }
    
    @Test("Decodes the mock products page")
    func mockPage() async throws {
        stub(200, Fixtures.pageData)
        
        let response = try await client.request(ProductResponseDTO.self, from: .products(limit: 2, skip: 0))
        
        #expect(response.products.map(\.id) == [1, 2])
        #expect(response.total == 194)
    }
    
    @Test("Non-2xx status fails with that code", arguments: [300, 400, 401, 403, 404, 429, 500, 502, 503, 599])
    func httpFailure(status: Int) async throws {
        // A decodable body proves the status check happens before decoding.
        stub(status, try Fixtures.json(try Fixtures.productObject()))
        
        let error = await requestError()
        
        #expect(error?.errorDescription == NetworkError.requestFailed(statusCode: status).errorDescription)
    }
    
    @Test("Bad bodies fail as decoding errors", arguments: [
        "", "not json", "{", "[]", "{}", "null", #"{"id":"one"}"#
    ])
    func decodingFailure(body: String) async {
        stub(200, Data(body.utf8))
        
        let error = await requestError()
        
        #expect(error?.errorDescription == NetworkError.decodingFailed.errorDescription)
    }
    
    @Test("A non-HTTP response is rejected")
    func nonHTTPResponse() async {
        MockURLProtocol.state.reset(.nonHTTP)
        
        let error = await requestError()
        
        #expect(error?.errorDescription == NetworkError.invalidResponse.errorDescription)
    }
    
    @Test("Transport failures become underlyingError", arguments: [
        URLError.Code.notConnectedToInternet, .timedOut, .cannotFindHost, .networkConnectionLost
    ])
    func transportFailure(code: URLError.Code) async {
        MockURLProtocol.state.reset(.failure(URLError(code)))
        
        let error = await requestError()
        
        guard case .underlyingError(let message) = error else {
            Issue.record("Expected underlyingError, got \(String(describing: error))")
            return
        }
        #expect(!message.isEmpty)
    }
    
    @Test("Cancelling the task ends an in-flight request with an error")
    func cancellation() async {
        let (started, continuation) = AsyncStream.makeStream(of: Void.self)
        MockURLProtocol.state.reset(.hang) { continuation.yield() }
        let task = Task { try await client.request(ProductDTO.self, from: .productDetail(productID: 1)) }
        
        var iterator = started.makeAsyncIterator()
        _ = await iterator.next()
        task.cancel()
        
        await #expect(throws: NetworkError.self) { _ = try await task.value }
    }
    
    @Test("HTTP errors keep their NetworkError case")
    func errorCaseIsPreserved() async {
        stub(401, Data())
        
        let error = await requestError()
        
        guard case .requestFailed(statusCode: 401) = error else {
            Issue.record("Expected requestFailed(401), got \(error)")
            return
        }
        
    }
}
