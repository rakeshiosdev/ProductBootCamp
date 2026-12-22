//
//  ProductCoordinatorTests.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//

@testable import ProductBootCamp
import Testing

@MainActor
@Suite("ProductCoordinator")
struct ProductCoordinatorTests {
    private func makeCoordinator() -> ProductCoordinator {
        let repository = MockProductRepository()
        return ProductCoordinator(
            fetchProductsUseCase: MockFetchProductsUseCase(),
            fetchProductDetailsUseCase: FetchProductDetailsUseCase(repository: repository)
        )
    }

    @Test("Starts at the root")
    func initialPath() {
        #expect(makeCoordinator().path.isEmpty)
    }

    @Test("Pushes routes but ignores a repeat of the top one")
    func push() {
        let coordinator = makeCoordinator()

        coordinator.showDetails(for: 1)
        coordinator.showDetails(for: 1)
        coordinator.showDetails(for: 2)
        coordinator.showDetails(for: 1)

        #expect(coordinator.path == [
            .details(productID: 1), .details(productID: 2), .details(productID: 1)
        ])
    }

    @Test("pop removes one route and is safe at the root")
    func pop() {
        let coordinator = makeCoordinator()
        coordinator.showDetails(for: 1)
        coordinator.showDetails(for: 2)

        coordinator.pop()
        #expect(coordinator.path == [.details(productID: 1)])

        coordinator.pop()
        coordinator.pop()
        #expect(coordinator.path.isEmpty)
    }

    @Test("popToRoot clears the path and is safe at the root")
    func popToRoot() {
        let coordinator = makeCoordinator()
        coordinator.showDetails(for: 1)
        coordinator.showDetails(for: 2)

        coordinator.popToRoot()
        coordinator.popToRoot()

        #expect(coordinator.path.isEmpty)
    }

    @Test("The list ViewModel is cached")
    func cachedListViewModel() {
        let coordinator = makeCoordinator()

        #expect(coordinator.productListViewModel() === coordinator.productListViewModel())
    }

    @Test("Selecting a product in the list navigates to it")
    func selectionNavigates() {
        let coordinator = makeCoordinator()

        coordinator.productListViewModel().selectProduct(Fixtures.product(id: 11))

        #expect(coordinator.path == [.details(productID: 11)])
    }

    @Test("Each detail ViewModel is new and carries its ID")
    func detailViewModels() {
        let coordinator = makeCoordinator()

        let first = coordinator.makeProductDetailsViewModel(productID: 3)
        let second = coordinator.makeProductDetailsViewModel(productID: 3)

        #expect(first.productID == 3)
        #expect(first !== second)
    }

    @Test("The list ViewModel does not retain the coordinator")
    func noRetainCycle() {
        var coordinator: ProductCoordinator? = makeCoordinator()
        weak var reference = coordinator
        let viewModel = coordinator?.productListViewModel()

        coordinator = nil

        #expect(reference == nil)
        viewModel?.selectProduct(Fixtures.product())
    }
}
