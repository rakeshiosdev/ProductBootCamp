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
        let networkClient = NetworkClient()
        
        let remoteDataSource = ProductRemoteDataSource(
            networkClient: networkClient
        )
        
        let productRepository = ProductRepositoryImpl(
            remoteDataSource: remoteDataSource
        )
        
        let productCoordinator = ProductCoordinator(
            fetchProductsUseCase: FetchProductsUseCase(repository: productRepository)
        )
        
        self.appCoordinator = AppCoordinator(
            productCoordinator: productCoordinator
        )
    }
}
