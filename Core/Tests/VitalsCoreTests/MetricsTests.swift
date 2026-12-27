import XCTest
@testable import VitalsCore

final class MetricsTests: XCTestCase {
    func testBatteryIncludesBothEndpoints() {
        for level in [0.0, 0.2, 0.75, 1.0] {
            XCTAssertEqual(Metrics.charge(level), level)
        }
    }

    func testUnavailableOrInvalidBattery() {
        for level in [-1.0, 1.01, Double.nan, Double.infinity] {
            XCTAssertNil(Metrics.charge(level))
        }
    }

    func testMissingAndInvalidStorage() {
        XCTAssertNil(Metrics.storage(free: nil, total: 5))
        XCTAssertNil(Metrics.storage(free: 1, total: nil))
        XCTAssertNil(Metrics.storage(free: 0, total: 0))
        XCTAssertNil(Metrics.storage(free: -1, total: 5))
        XCTAssertNil(Metrics.storage(free: 6, total: 5))
    }

    func testFullAndEmptyVolumes() {
        XCTAssertEqual(Metrics.storage(free: 0, total: 5)?.free, 0)
        XCTAssertEqual(Metrics.storage(free: 5, total: 5)?.free, 5)
    }

    func testBinaryMemoryUnits() {
        XCTAssertEqual(Metrics.gibibytes(1_610_612_736), 1.5)
    }
}
