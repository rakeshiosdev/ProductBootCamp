//
//  Mocks.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//

@testable import ProductBootCamp

@MainActor
final class MockFetchProductsUseCase: FetchProductsUseCaseProtocol {
    struct Call: Equatable {
        let limit: Int
        let skip: Int
    }

    /// Consumed in order, one per call.
    var results: [Result<[Product], any Error>]
    var gate: Gate?
    private(set) var calls: [Call] = []

    init(_ results: [Result<[Product], any Error>] = []) {
        self.results = results
    }

    func execute(limit: Int, skip: Int) async throws -> [Product] {
        calls.append(Call(limit: limit, skip: skip))
        await gate?.pass()
        guard !results.isEmpty else { throw StubError(message: "Unexpected call") }
        return try results.removeFirst().get()
    }
}

@MainActor
final class MockProductRepository: ProductRepository {
    var productsResult: Result<[Product], any Error> = .success([])
    var detailResults: [Result<Product, any Error>] = []
    var gate: Gate?
    private(set) var pageRequests: [(limit: Int, skip: Int)] = []
    private(set) var detailRequests: [Int] = []

    func fetchProducts(limit: Int, skip: Int) async throws -> [Product] {
        pageRequests.append((limit, skip))
        return try productsResult.get()
    }

    func fetchProductDetails(productID: Int) async throws -> Product {
        detailRequests.append(productID)
        await gate?.pass()
        guard !detailResults.isEmpty else { throw StubError(message: "Unexpected call") }
        return try detailResults.removeFirst().get()
    }
}

@MainActor
final class MockNetworkClient: NetworkClientProtocol {
    var result: Result<any Sendable, any Error>
    private(set) var endpoints: [APIEndpoint] = []

    init(result: Result<any Sendable, any Error>) {
        self.result = result
    }

    func request<T: Decodable & Sendable>(_ type: T.Type, from endpoint: APIEndpoint) async throws -> T {
        endpoints.append(endpoint)
        guard let value = try result.get() as? T else {
            throw StubError(message: "Repository requested an unexpected type")
        }
        return value
    }
}
