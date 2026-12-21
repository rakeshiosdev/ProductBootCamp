//
//  AppCoordinator.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation

@MainActor
final class AppCoordinator {
    let productCoordinator: ProductCoordinator
    
    init(productCoordinator: ProductCoordinator) {
        self.productCoordinator = productCoordinator
    }
}
