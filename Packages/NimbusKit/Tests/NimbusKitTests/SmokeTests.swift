import XCTest
@testable import NimbusKit

final class SmokeTests: XCTestCase {
    func testVersionIsSet() {
        XCTAssertFalse(NimbusKit.version.isEmpty)
    }
}
