//
//  ProductCoordinator.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class ProductCoordinator {
    var path: [ProductRoute] = []
    private let fetchProductsUseCase: FetchProductsUseCaseProtocol
    private let fetchProductDetailsUseCase: FetchProductDetailsUseCase
    @ObservationIgnored private var listViewModel: ProductListViewModel?
    init(fetchProductsUseCase: FetchProductsUseCaseProtocol, fetchProductDetailsUseCase: FetchProductDetailsUseCase) {
        self.fetchProductsUseCase = fetchProductsUseCase
        self.fetchProductDetailsUseCase = fetchProductDetailsUseCase
    }
    // MARK: - Screen construction
    func productListViewModel() -> ProductListViewModel {
        if let listViewModel {
            return listViewModel
        }
        let viewModel = ProductListViewModel(
            fetchProductsUseCase: fetchProductsUseCase,
            onSelectProduct: { [weak self] product in
                self?.showDetails(for: product.id)
            }
        )
        listViewModel = viewModel
        return viewModel
    }
    func makeProductDetailsViewModel(productID: Int) -> ProductDetailsViewModel {
        ProductDetailsViewModel(productID: productID, fetchProductDetailsUseCase: fetchProductDetailsUseCase )
    }
    // MARK: - Navigation
    func showDetails(for productID: Int) {
        push(.details(productID: productID))
    }
    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }
    func popToRoot() {
        guard !path.isEmpty else { return }
        path.removeAll()
    }
    private func push(_ route: ProductRoute) {
        guard path.last != route else { return }
        path.append(route)
    }
}
