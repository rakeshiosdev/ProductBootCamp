//
//  Gate.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//

@MainActor
final class Gate {
    private var isOpen = false
    private var hasArrived = false
    private var blocked: [CheckedContinuation<Void, Never>] = []
    private var observers: [CheckedContinuation<Void, Never>] = []

    /// Called by the mock.
    func pass() async {
        hasArrived = true
        observers.forEach { $0.resume() }
        observers.removeAll()
        guard !isOpen else { return }
        await withCheckedContinuation { blocked.append($0) }
    }

    /// Called by the test: returns once the mock has been reached.
    func waitForArrival() async {
        guard !hasArrived else { return }
        await withCheckedContinuation { observers.append($0) }
    }

    func open() {
        isOpen = true
        blocked.forEach { $0.resume() }
        blocked.removeAll()
    }
}
