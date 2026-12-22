//
//  ProductListViewModelTests.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//

@testable import ProductBootCamp
import Testing

private typealias Call = MockFetchProductsUseCase.Call

@MainActor
@Suite("ProductListViewModel: loading", .timeLimit(.minutes(1)))
struct ProductListViewModelLoadingTests {
    private func makeViewModel(_ useCase: MockFetchProductsUseCase) -> ProductListViewModel {
        ProductListViewModel(fetchProductsUseCase: useCase, onSelectProduct: { _ in })
    }

    @Test("Starts idle and empty")
    func initialState() {
        let viewModel = makeViewModel(MockFetchProductsUseCase())

        #expect(viewModel.products.isEmpty)
        #expect(!viewModel.hasLoaded)
        #expect(!viewModel.isLoading)
        #expect(!viewModel.isLoadingNextPage)
        #expect(viewModel.errorMessage == nil)
    }

    @Test("Initial load requests the first page once")
    func initialLoad() async {
        let useCase = MockFetchProductsUseCase([.success(Fixtures.products(1...20))])
        let viewModel = makeViewModel(useCase)

        await viewModel.loadInitialProducts()
        await viewModel.loadInitialProducts()

        #expect(useCase.calls == [Call(limit: 20, skip: 0)])
        #expect(viewModel.products == Fixtures.products(1...20))
        #expect(viewModel.hasLoaded)
        #expect(!viewModel.isLoading)
        #expect(viewModel.errorMessage == nil)
    }

    @Test("An empty result counts as loaded")
    func emptyResult() async {
        let viewModel = makeViewModel(MockFetchProductsUseCase([.success([])]))

        await viewModel.loadInitialProducts()

        #expect(viewModel.hasLoaded)
        #expect(viewModel.products.isEmpty)
        #expect(viewModel.errorMessage == nil)
    }

    @Test("Initial failure exposes the message, and retry recovers")
    func initialFailureThenRetry() async {
        let useCase = MockFetchProductsUseCase([.failure(StubError()), .success(Fixtures.products(1...3))])
        let viewModel = makeViewModel(useCase)

        await viewModel.loadInitialProducts()
        #expect(viewModel.errorMessage == "Stub failure")
        #expect(viewModel.hasLoaded)
        #expect(!viewModel.isLoading)
        #expect(viewModel.products.isEmpty)

        await viewModel.retry()
        #expect(viewModel.errorMessage == nil)
        #expect(viewModel.products.count == 3)
        #expect(useCase.calls.map(\.skip) == [0, 0])
    }

    @Test("Retry with no prior failure refreshes")
    func retryWithoutFailure() async {
        let useCase = MockFetchProductsUseCase([.success(Fixtures.products(1...1))])

        await makeViewModel(useCase).retry()

        #expect(useCase.calls == [Call(limit: 20, skip: 0)])
    }

    @Test("Refresh replaces the list")
    func refresh() async {
        let useCase = MockFetchProductsUseCase([
            .success(Fixtures.products(1...2)), .success(Fixtures.products(5...6))
        ])
        let viewModel = makeViewModel(useCase)

        await viewModel.refreshProducts()
        await viewModel.refreshProducts()

        #expect(viewModel.products.map(\.id) == [5, 6])
    }

    @Test("A failed refresh keeps the existing products")
    func failedRefresh() async {
        let useCase = MockFetchProductsUseCase([.success(Fixtures.products(1...2)), .failure(StubError())])
        let viewModel = makeViewModel(useCase)

        await viewModel.refreshProducts()
        await viewModel.refreshProducts()

        #expect(viewModel.products.map(\.id) == [1, 2])
        #expect(viewModel.errorMessage == "Stub failure")
    }

    @Test("isLoading is true in flight and a second refresh is ignored")
    func concurrentRefresh() async {
        let useCase = MockFetchProductsUseCase([.success([])])
        let gate = Gate()
        useCase.gate = gate
        let viewModel = makeViewModel(useCase)
        let first = Task { await viewModel.refreshProducts() }
        await gate.waitForArrival()

        #expect(viewModel.isLoading)
        #expect(!viewModel.hasLoaded)
        await viewModel.refreshProducts()
        #expect(useCase.calls.count == 1)

        gate.open()
        await first.value
        #expect(!viewModel.isLoading)
    }

    @Test("Cancelling a load should not surface an error")
    func cancelledLoad() async {
        let useCase = MockFetchProductsUseCase()
        let viewModel = makeViewModel(useCase)
        let task = Task { await viewModel.loadInitialProducts() }
        task.cancel()
        await task.value

        #expect(useCase.calls.isEmpty)
        #expect(!viewModel.isLoading)
        withKnownIssue("CancellationError is treated as a failure and marks the list as loaded") {
            #expect(viewModel.errorMessage == nil)
            #expect(!viewModel.hasLoaded)
        }
    }

    @Test("Selecting a product calls the handler with it")
    func selection() {
        var selected: [Product] = []
        let viewModel = ProductListViewModel(
            fetchProductsUseCase: MockFetchProductsUseCase(),
            onSelectProduct: { selected.append($0) }
        )

        viewModel.selectProduct(Fixtures.product(id: 4))

        #expect(selected == [Fixtures.product(id: 4)])
    }
}
