//
//  ProductRepositoryImplTests.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//

import Foundation
@testable import ProductBootCamp
import Testing

@MainActor
@Suite("ProductRepositoryImpl")
struct ProductRepositoryImplTests {
    private func page(_ ids: [Int]) -> ProductResponseDTO {
        ProductResponseDTO(products: ids.map { Fixtures.productDTO(id: $0) }, total: 100, skip: 0, limit: 20)
    }

    @Test("Requests the page endpoint and returns domain models", arguments: [(20, 0), (20, 20), (5, 95)])
    func fetchProducts(limit: Int, skip: Int) async throws {
        let client = MockNetworkClient(result: .success(page([1, 2])))
        let repository = ProductRepositoryImpl(networkClient: client)

        let products: [Product] = try await repository.fetchProducts(limit: limit, skip: skip)

        #expect(products.map(\.id) == [1, 2])
        #expect(client.endpoints.count == 1)
        guard case let .products(sentLimit, sentSkip) = client.endpoints.first else {
            Issue.record("Wrong endpoint")
            return
        }
        #expect(sentLimit == limit)
        #expect(sentSkip == skip)
    }

    @Test("Returns the mock products as domain models")
    func mockProducts() async throws {
        let repository = ProductRepositoryImpl(networkClient: MockNetworkClient(result: .success(Fixtures.page)))

        let products = try await repository.fetchProducts(limit: 2, skip: 0)

        #expect(products.map(\.brand) == ["Essence", "Glamour Beauty"])
    }

    @Test("An empty response gives an empty array")
    func emptyPage() async throws {
        let repository = ProductRepositoryImpl(networkClient: MockNetworkClient(result: .success(page([]))))

        #expect(try await repository.fetchProducts(limit: 20, skip: 0).isEmpty)
    }

    @Test("Requests the detail endpoint and maps the result")
    func fetchDetails() async throws {
        let client = MockNetworkClient(result: .success(Fixtures.productDTO(id: 42)))
        let repository = ProductRepositoryImpl(networkClient: client)
 
        let product: Product = try await repository.fetchProductDetails(productID: 42)

        #expect(product.id == 42)
        guard case .productDetail(productID: 42) = client.endpoints.first else {
            Issue.record("Wrong endpoint")
            return
        }
    }

    @Test("Propagates client errors from both methods")
    func errors() async {
        let repository = ProductRepositoryImpl(networkClient: MockNetworkClient(result: .failure(StubError())))

        await #expect(throws: StubError()) { _ = try await repository.fetchProducts(limit: 20, skip: 0) }
        await #expect(throws: StubError()) { _ = try await repository.fetchProductDetails(productID: 1) }
    }
}
