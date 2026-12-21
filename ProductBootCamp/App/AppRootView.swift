//
//  AppRootView.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import SwiftUI

struct AppRootView: View {
    let coordinator: AppCoordinator

    var body: some View {
        ProductFlowView(coordinator: coordinator.productCoordinator)
    }
}
