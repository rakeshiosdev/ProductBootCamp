//
//  ProductListPaginationTests.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//

@testable import ProductBootCamp
import Testing

@MainActor
@Suite("ProductListViewModel: pagination", .timeLimit(.minutes(1)))
struct ProductListPaginationTests {
    private let firstPage = Fixtures.products(1...20)
    private let lastProduct = Fixtures.product(id: 20)

    private func loadedViewModel(
        then results: [Result<[Product], any Error>]
    ) async -> (ProductListViewModel, MockFetchProductsUseCase) {
        let useCase = MockFetchProductsUseCase([.success(firstPage)] + results)
        let viewModel = ProductListViewModel(fetchProductsUseCase: useCase, onSelectProduct: { _ in })
        await viewModel.loadInitialProducts()
        return (viewModel, useCase)
    }

    @Test("Reaching the last row appends the next page")
    func nextPage() async {
        let (viewModel, useCase) = await loadedViewModel(then: [.success(Fixtures.products(21...40))])

        await viewModel.loadMoreIfNeeded(after: lastProduct)

        #expect(useCase.calls.map(\.skip) == [0, 20])
        #expect(viewModel.products == Fixtures.products(1...40))
        #expect(!viewModel.isLoadingNextPage)
    }

    @Test("Other rows do not trigger a load", arguments: [1, 19, 999])
    func otherRows(id: Int) async {
        let (viewModel, useCase) = await loadedViewModel(then: [])

        await viewModel.loadMoreIfNeeded(after: Fixtures.product(id: id))

        #expect(useCase.calls.count == 1)
    }

    @Test("A short or empty page ends pagination", arguments: [0, 1, 19])
    func endOfList(count: Int) async {
        let page = (0..<count).map { Fixtures.product(id: 21 + $0) }
        let (viewModel, useCase) = await loadedViewModel(then: [.success(page)])

        await viewModel.loadMoreIfNeeded(after: lastProduct)
        if let last = viewModel.products.last {
            await viewModel.loadMoreIfNeeded(after: last)
        }

        #expect(useCase.calls.count == 2)
        #expect(viewModel.products.count == 20 + count)
    }

    @Test("A failed page keeps data, blocks scrolling, and retry resumes at the same offset")
    func failureThenRetry() async {
        let (viewModel, useCase) = await loadedViewModel(
            then: [.failure(StubError()), .success(Fixtures.products(21...25))]
        )

        await viewModel.loadMoreIfNeeded(after: lastProduct)
        #expect(viewModel.errorMessage == "Stub failure")
        #expect(viewModel.products == firstPage)
        #expect(!viewModel.isLoadingNextPage)

        await viewModel.loadMoreIfNeeded(after: lastProduct)
        #expect(useCase.calls.count == 2)

        await viewModel.retry()
        #expect(useCase.calls.map(\.skip) == [0, 20, 20])
        #expect(viewModel.errorMessage == nil)
        #expect(viewModel.products == Fixtures.products(1...25))
    }

    @Test("Refreshing after the last page re-enables pagination")
    func refreshResetsPagination() async {
        let (viewModel, useCase) = await loadedViewModel(
            then: [.success([]), .success(firstPage), .success([])]
        )

        await viewModel.loadMoreIfNeeded(after: lastProduct)
        await viewModel.refreshProducts()
        await viewModel.loadMoreIfNeeded(after: lastProduct)

        #expect(useCase.calls.map(\.skip) == [0, 20, 0, 20])
    }

    @Test("While a page is in flight, further paging and refresh are ignored")
    func concurrency() async {
        let (viewModel, useCase) = await loadedViewModel(then: [.success([])])
        let gate = Gate()
        useCase.gate = gate
        let paging = Task { await viewModel.loadMoreIfNeeded(after: lastProduct) }
        await gate.waitForArrival()

        #expect(viewModel.isLoadingNextPage)
        #expect(!viewModel.isLoading)
        await viewModel.loadMoreIfNeeded(after: lastProduct)
        await viewModel.refreshProducts()
        #expect(useCase.calls.count == 2)

        gate.open()
        await paging.value
        #expect(!viewModel.isLoadingNextPage)
    }
}
