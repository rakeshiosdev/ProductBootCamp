//
//  ProductDetailsViewModelTests.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//

@testable import ProductBootCamp
import Testing

@MainActor
@Suite("ProductDetailsViewModel", .timeLimit(.minutes(1)))
struct ProductDetailsViewModelTests {
    private let repository = MockProductRepository()

    private func makeViewModel(productID: Int = 5) -> ProductDetailsViewModel {
        ProductDetailsViewModel(
            productID: productID,
            fetchProductDetailsUseCase: FetchProductDetailsUseCase(repository: repository)
        )
    }

    @Test("Starts idle with no data")
    func initialState() {
        let viewModel = makeViewModel()

        #expect(viewModel.productID == 5)
        #expect(viewModel.product == nil)
        #expect(!viewModel.isLoading)
        #expect(viewModel.errorMessage == nil)
    }

    @Test("Loads the requested product")
    func success() async {
        repository.detailResults = [.success(Fixtures.product(id: 5))]
        let viewModel = makeViewModel()

        await viewModel.loadProductDetails()

        #expect(repository.detailRequests == [5])
        #expect(viewModel.product == Fixtures.product(id: 5))
        #expect(!viewModel.isLoading)
        #expect(viewModel.errorMessage == nil)
    }

    @Test("Failure shows the message and a retry clears it")
    func failureThenRetry() async {
        repository.detailResults = [.failure(StubError()), .success(Fixtures.product(id: 5))]
        let viewModel = makeViewModel()

        await viewModel.loadProductDetails()
        #expect(viewModel.errorMessage == "Stub failure")
        #expect(viewModel.product == nil)
        #expect(!viewModel.isLoading)

        await viewModel.loadProductDetails()
        #expect(viewModel.errorMessage == nil)
        #expect(viewModel.product == Fixtures.product(id: 5))
    }

    @Test("A failed reload keeps the previous product")
    func failedReload() async {
        repository.detailResults = [.success(Fixtures.product(id: 5)), .failure(StubError())]
        let viewModel = makeViewModel()

        await viewModel.loadProductDetails()
        await viewModel.loadProductDetails()

        #expect(viewModel.product == Fixtures.product(id: 5))
        #expect(viewModel.errorMessage == "Stub failure")
    }

    @Test("isLoading is true in flight and a second load is ignored")
    func concurrentLoad() async {
        repository.detailResults = [.success(Fixtures.product(id: 5))]
        let gate = Gate()
        repository.gate = gate
        let viewModel = makeViewModel()
        let first = Task { await viewModel.loadProductDetails() }
        await gate.waitForArrival()

        #expect(viewModel.isLoading)
        await viewModel.loadProductDetails()
        #expect(repository.detailRequests == [5])

        gate.open()
        await first.value
        #expect(!viewModel.isLoading)
    }

    @Test("Cancelling a load should not surface an error")
    func cancelledLoad() async {
        let viewModel = makeViewModel()
        let task = Task { await viewModel.loadProductDetails() }
        task.cancel()
        await task.value

        #expect(repository.detailRequests.isEmpty)
        #expect(!viewModel.isLoading)
        withKnownIssue("CancellationError is shown to the user as an error") {
            #expect(viewModel.errorMessage == nil)
        }
    }
}
