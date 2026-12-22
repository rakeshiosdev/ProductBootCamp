//
//  UseCaseTests.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//

@testable import ProductBootCamp
import Testing

@MainActor
@Suite("Use cases")
struct UseCaseTests {
    private let repository = MockProductRepository()

    @Test("Fetch products forwards paging values unvalidated", arguments: [(20, 0), (20, 40), (0, -1)])
    func forwardsPaging(limit: Int, skip: Int) async throws {
        repository.productsResult = .success(Fixtures.products(1...2))

        let products = try await FetchProductsUseCase(repository: repository).execute(limit: limit, skip: skip)

        #expect(products == Fixtures.products(1...2))
        #expect(repository.pageRequests.count == 1)
        #expect(repository.pageRequests.first?.limit == limit)
        #expect(repository.pageRequests.first?.skip == skip)
    }

    @Test("Fetch products returns an empty result")
    func empty() async throws {
        let products = try await FetchProductsUseCase(repository: repository).execute(limit: 20, skip: 0)

        #expect(products.isEmpty)
    }

    @Test("Fetch products propagates errors")
    func productsError() async {
        repository.productsResult = .failure(StubError())
        let useCase = FetchProductsUseCase(repository: repository)

        await #expect(throws: StubError()) { _ = try await useCase.execute(limit: 20, skip: 0) }
    }

    @Test("Fetch details forwards the ID and returns the product")
    func details() async throws {
        repository.detailResults = [.success(Fixtures.product(id: 3))]

        let product = try await FetchProductDetailsUseCase(repository: repository).execute(productID: 3)

        #expect(product == Fixtures.product(id: 3))
        #expect(repository.detailRequests == [3])
    }

    @Test("Fetch details propagates errors")
    func detailsError() async {
        repository.detailResults = [.failure(StubError())]
        let useCase = FetchProductDetailsUseCase(repository: repository)

        await #expect(throws: StubError()) { _ = try await useCase.execute(productID: 3) }
    }
}
