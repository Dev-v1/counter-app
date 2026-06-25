import XCTest
@testable import CounterApp

final class CounterStoreTests: XCTestCase {
    func testIncrementDecrementAndReset() async {
        await MainActor.run {
            let store = CounterStore(counterCount: 1)
            store.increment(0)
            XCTAssertEqual(store.counters[0].value, 1)
            store.decrement(0)
            XCTAssertEqual(store.counters[0].value, 0)
            store.increment(0)
            store.resetAll()
            XCTAssertEqual(store.counters[0].value, 0)
        }
    }

    func testZeroStepFallsBackToOne() async {
        await MainActor.run {
            let store = CounterStore(counterCount: 1)
            store.counters[0].step = 0
            store.increment(0)
            XCTAssertEqual(store.counters[0].value, 1)
            store.decrement(0)
            XCTAssertEqual(store.counters[0].value, 0)
        }
    }

    func testHistoryRecordsOnlyWhenEnabled() async {
        await MainActor.run {
            let store = CounterStore(counterCount: 1)
            store.increment(0)
            XCTAssertTrue(store.counters[0].history.isEmpty)
            store.counters[0].historyEnabled = true
            store.increment(0)
            XCTAssertEqual(store.counters[0].history.count, 1)
            XCTAssertEqual(store.counters[0].history.first?.valueAfterChange, 2)
        }
    }
}
