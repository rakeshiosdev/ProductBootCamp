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
    private let fetchProductsUseCase: FetchProductsUseCase
    @ObservationIgnored private var listViewModel: ProductListViewModel?
    init(fetchProductsUseCase: FetchProductsUseCase) {
        self.fetchProductsUseCase = fetchProductsUseCase
    }
    // MARK: - Screen construction
    func productListViewModel() -> ProductListViewModel {
        if let listViewModel {
            return listViewModel
        }
        let viewModel = ProductListViewModel(
            fetchProductsUseCase: fetchProductsUseCase,
            onSelectProduct: { [weak self] product in
                self?.showDetails(for: product)
            }
        )
        listViewModel = viewModel
        return viewModel
    }
    func makeProductDetailsViewModel(product: Product) -> ProductDetailsViewModel {
        ProductDetailsViewModel(product: product)
    }
    // MARK: - Navigation
    func showDetails(for product: Product) {
        push(.details(product))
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
