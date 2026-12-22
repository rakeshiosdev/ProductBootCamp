//
//  ProductEntityTests.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//

@testable import ProductBootCamp
import Testing

@MainActor
@Suite("Domain entities")
struct ProductEntityTests {
    @Test("Equal values are equal and hash alike")
    func equality() {
        #expect(Fixtures.product() == Fixtures.product())
        #expect(Set([Fixtures.product(), Fixtures.product()]).count == 1)
    }

    @Test("Equality covers more than the ID")
    func inequality() {
        #expect(Fixtures.product(title: "A") != Fixtures.product(title: "B"))
    }

    @Test("Identity is the product ID")
    func identity() {
        #expect(Fixtures.product(id: 8).id == 8)
    }

    @Test("Reviews compare by value")
    func reviewEquality() {
        let review = Review(rating: 5, comment: "Great", reviewerName: "Ann")

        #expect(review == Review(rating: 5, comment: "Great", reviewerName: "Ann"))
        #expect(review != Review(rating: 4, comment: "Great", reviewerName: "Ann"))
    }
}
