//
//  PriceTransformer.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 23/12/26.
//

import Foundation

nonisolated enum PriceTransformer {
    static func transform(_ value: Double) -> Decimal {
        // Going through String turns 9.99 into exactly 9.99.
        Decimal(string: String(value), locale: Locale(identifier: "en_US_POSIX"))
            ?? Decimal(value)
    }
}
