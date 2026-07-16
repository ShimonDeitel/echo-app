import XCTest
@testable import Echo

final class EchoTests: XCTestCase {
    func testNewSayingHasCountOne() {
        let saying = SayingEntry(text: "Test phrase")
        XCTAssertEqual(saying.count, 1)
    }

    func testLogAgainIncrementsCount() {
        var saying = SayingEntry(text: "Test phrase")
        saying.logAgain()
        saying.logAgain()
        XCTAssertEqual(saying.count, 3)
    }

    func testHeatColorClimbsWithCount() {
        let low = ECTheme.heatColor(count: 0)
        let high = ECTheme.heatColor(count: 10)
        XCTAssertNotEqual(low, high)
    }

    func testHeatGlowRadiusClimbsWithCount() {
        let low = ECTheme.heatGlowRadius(count: 0)
        let high = ECTheme.heatGlowRadius(count: 10)
        XCTAssertGreaterThan(high, low)
    }

    @MainActor
    func testStoreAddSayingRespectsFreeLimit() {
        let store = EchoStore()
        for saying in store.sayings { store.deleteSaying(saying.id) }
        XCTAssertTrue(store.addSaying(text: "A", isPro: false))
        XCTAssertTrue(store.addSaying(text: "B", isPro: false))
        XCTAssertTrue(store.addSaying(text: "C", isPro: false))
        XCTAssertTrue(store.addSaying(text: "D", isPro: false))
        XCTAssertTrue(store.addSaying(text: "E", isPro: false))
        XCTAssertFalse(store.addSaying(text: "F", isPro: false))
        XCTAssertTrue(store.addSaying(text: "F", isPro: true))
    }

    @MainActor
    func testLogAgainViaStoreIncrementsCount() {
        let store = EchoStore()
        for saying in store.sayings { store.deleteSaying(saying.id) }
        store.addSaying(text: "Repeat me", isPro: false)
        let saying = store.sayings[0]
        XCTAssertEqual(saying.count, 1)
        store.logAgain(saying.id)
        store.logAgain(saying.id)
        XCTAssertEqual(store.sayings[0].count, 3)
    }

    @MainActor
    func testUpdateSayingChangesText() {
        let store = EchoStore()
        for saying in store.sayings { store.deleteSaying(saying.id) }
        store.addSaying(text: "Original", isPro: false)
        let saying = store.sayings[0]
        store.updateSaying(saying.id, text: "Updated")
        XCTAssertEqual(store.sayings[0].text, "Updated")
    }

    @MainActor
    func testDeleteSayingRemovesIt() {
        let store = EchoStore()
        for saying in store.sayings { store.deleteSaying(saying.id) }
        store.addSaying(text: "Removable", isPro: false)
        let saying = store.sayings[0]
        store.deleteSaying(saying.id)
        XCTAssertTrue(store.sayings.isEmpty)
    }
}
