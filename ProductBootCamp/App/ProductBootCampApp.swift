//
//  ProductBootCampApp.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import SwiftUI

@main
struct ProductBootCampApp: App {
    @State private var container = AppContainer()
    var body: some Scene {
        WindowGroup {
            AppRootView(coordinator: container.appCoordinator)
        }
    }
}
