import StoreKitTest
import XCTest

@testable import PTPApp

@MainActor
final class TipJarTests: XCTestCase {
    func testLoadsThreeTipsAndBuysOne() async throws {
        let session = try SKTestSession(configurationFileNamed: "Tips")
        session.resetToDefaultState()
        session.disableDialogs = true
        session.clearTransactions()
        let jar = TipJar()
        await jar.load()
        // `xcodebuild test` from the command line does not sync the .storekit file on iOS 26 Simulators
        // (Apple feedback FB22237318), so StoreKit returns no products. Run with ⌘U in Xcode.
        guard let smallest = jar.products.first else {
            throw XCTSkip("StoreKit test configuration not loaded; run this test from Xcode")
        }
        XCTAssertEqual(jar.products.map(\.id), TipJar.productIDs)
        await jar.buy(smallest)
        XCTAssertTrue(jar.thanked)
    }
}
