import Observation
import StoreKit

@MainActor
@Observable
final class TipJar {
    static let productIDs = [
        "com.lmadisha.ptp.tip.small",
        "com.lmadisha.ptp.tip.medium",
        "com.lmadisha.ptp.tip.large",
    ]

    private(set) var products: [Product] = []
    private(set) var thanked = false
    private(set) var isPurchasing = false

    /// Starts the listener. Called at launch: StoreKit emits unfinished transactions once, right after launch.
    static func listen() { _ = transactionUpdates }

    // Keep listening after Settings closes so delayed tips can still finish.
    private static let transactionUpdates = Task { @MainActor in
        for await update in Transaction.updates {
            if case .verified(let transaction) = update, productIDs.contains(transaction.productID) {
                await transaction.finish()
            }
        }
    }

    func load() async {
        let availableProducts = try? await Product.products(for: Self.productIDs)
        products = (availableProducts ?? []).sorted { $0.price < $1.price }
    }

    func buy(_ product: Product) async {
        guard !isPurchasing else { return }
        isPurchasing = true
        defer { isPurchasing = false }

        if case .success(.verified(let transaction)) = try? await product.purchase() {
            await transaction.finish()
            thanked = true
        }
    }
}
