//
//  AppContainer.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation
import Observation

@MainActor
final class AppContainer {
    let appCoordinator: AppCoordinator
    init() {
        // MARK: - Network
        let networkClient = NetworkClient()
        // MARK: - Repositories
        let productRepository = ProductRepositoryImpl(networkClient: networkClient)
        // MARK: - Use Cases
        let fetchProductsUseCase = FetchProductsUseCase(
            repository: productRepository
        )
        let fetchProductDetailsUseCase = FetchProductDetailsUseCase(
            repository: productRepository
        )
        // MARK: - Coordinators
        let factory = DefaultProductViewModelFactory(
            fetchProductsUseCase: fetchProductsUseCase,
            fetchProductDetailsUseCase: fetchProductDetailsUseCase
        )
        let productCoordinator = ProductCoordinator(factory: factory)
        self.appCoordinator = AppCoordinator(
            productCoordinator: productCoordinator
        )
    }
}
