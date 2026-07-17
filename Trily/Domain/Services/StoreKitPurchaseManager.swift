import Foundation
import StoreKit

@MainActor
final class StoreKitPurchaseManager: NSObject {
    static let shared = StoreKitPurchaseManager()

    private var productsRequest: SKProductsRequest?
    private var requestedProductID: String?
    private var completion: ((Result<String, Error>) -> Void)?

    private override init() {
        super.init()
        SKPaymentQueue.default().add(self)
    }

    func purchase(
        productID: String,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        guard self.completion == nil else {
            completion(.failure(StoreKitPurchaseError.purchaseInProgress))
            return
        }
        guard SKPaymentQueue.canMakePayments() else {
            completion(.failure(StoreKitPurchaseError.transactionsDisabled))
            return
        }

        requestedProductID = productID
        self.completion = completion
        let request = SKProductsRequest(productIdentifiers: [productID])
        productsRequest = request
        request.delegate = self
        request.start()
    }

    private func finish(with result: Result<String, Error>) {
        productsRequest?.cancel()
        productsRequest = nil
        requestedProductID = nil
        let completion = completion
        self.completion = nil
        completion?(result)
    }
}

extension StoreKitPurchaseManager: SKProductsRequestDelegate {
    nonisolated func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        let products = response.products
        Task { @MainActor [weak self] in
            guard let self else { return }
            guard let requestedProductID,
                  let product = products.first(where: { $0.productIdentifier == requestedProductID }) else {
                finish(with: .failure(StoreKitPurchaseError.productUnavailable))
                return
            }
            SKPaymentQueue.default().add(SKPayment(product: product))
        }
    }

    nonisolated func request(_ request: SKRequest, didFailWithError error: Error) {
        Task { @MainActor [weak self] in
            self?.finish(with: .failure(error))
        }
    }
}

extension StoreKitPurchaseManager: SKPaymentTransactionObserver {
    nonisolated func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            for transaction in transactions {
                guard transaction.payment.productIdentifier == requestedProductID else { continue }

                switch transaction.transactionState {
                case .purchased:
                    let productID = transaction.payment.productIdentifier
                    queue.finishTransaction(transaction)
                    finish(with: .success(productID))
                case .failed:
                    let error = transaction.error
                    queue.finishTransaction(transaction)
                    if (error as? SKError)?.code == .paymentCancelled {
                        finish(with: .failure(StoreKitPurchaseError.cancelled))
                    } else {
                        finish(with: .failure(error ?? StoreKitPurchaseError.transactionFailed))
                    }
                case .deferred:
                    finish(with: .failure(StoreKitPurchaseError.deferred))
                case .purchasing, .restored:
                    break
                @unknown default:
                    break
                }
            }
        }
    }
}

enum StoreKitPurchaseError: LocalizedError {
    case cancelled
    case deferred
    case transactionsDisabled
    case productUnavailable
    case purchaseInProgress
    case transactionFailed

    var errorDescription: String? {
        switch self {
        case .cancelled:
            return "Purchase cancelled."
        case .deferred:
            return "The purchase is waiting for approval."
        case .transactionsDisabled:
            return "In-app purchases are disabled on this device."
        case .productUnavailable:
            return "This product is currently unavailable."
        case .purchaseInProgress:
            return "Another purchase is already in progress."
        case .transactionFailed:
            return "The purchase could not be completed."
        }
    }
}
