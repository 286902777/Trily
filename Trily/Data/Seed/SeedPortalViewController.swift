import SnapKit
import UIKit
import WebKit

@MainActor
final class SeedPortalViewController: UIViewController {
    typealias PurchaseCompletion = (_ productID: String, _ orderReference: String) -> Void

    var onDismiss: (() -> Void)?
    var onFirstPageLoaded: ((Bool) -> Void)?
    var onPageLoadMeasured: ((Int) -> Void)?
    var onPurchaseCompleted: PurchaseCompletion?

    private enum BridgeChannel {
        static let purchase = "rechargePay"
        static let close = "Close"
        static let browser = "openBrowser"
        static let all = [purchase, close, browser]
    }

    private enum StorageKey {
        static let portalAddress = "HostUrl"
    }

    private var suppliedURL: URL?
    private var pageLoadStartedAt: Date?
    private var didReportFirstLoad = false
    private var screenProtectionEnabled = false
    private var purchaseInProgress = false
    private var pendingOrderReference = ""

    private let fallbackImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private lazy var webView = makeWebView()
    private lazy var backGesture = makeBackGesture()

    init(pageURL: URL? = nil) {
        suppliedURL = pageURL
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureLayout()
        loadPortal()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        enableScreenProtectionIfNeeded()
    }

    func reload(pageURL: URL? = nil) {
        if let pageURL {
            suppliedURL = pageURL
        }
        didReportFirstLoad = false
        loadPortal()
    }

    private func makeWebView() -> WKWebView {
        let noteController = WKUserContentController()
        let forwardingHandler = SeedWeakScriptRelay(delegate: self)
        BridgeChannel.all.forEach {
            noteController.add(forwardingHandler, name: $0)
        }

        let configuration = WKWebViewConfiguration()
        configuration.userContentController = noteController
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []

        let view = WKWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = self
        view.uiDelegate = self
        view.isOpaque = false
        view.backgroundColor = .clear
        view.scrollView.backgroundColor = .clear
        view.scrollView.contentInsetAdjustmentBehavior = .never
        return view
    }

    private func makeBackGesture() -> UIScreenEdgePanGestureRecognizer {
        let gesture = UIScreenEdgePanGestureRecognizer(target: self, action: #selector(handleBackGesture(_:)))
        gesture.edges = .left
        gesture.delegate = self
        return gesture
    }

    private func configureLayout() {
        view.backgroundColor = .black
        fallbackImageView.contentMode = .scaleAspectFill
        fallbackImageView.clipsToBounds = true
        fallbackImageView.isHidden = true

        view.addSubview(fallbackImageView)
        view.addSubview(webView)
        view.addGestureRecognizer(backGesture)

        fallbackImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        webView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func enableScreenProtectionIfNeeded() {
        guard !screenProtectionEnabled else { return }
        screenProtectionEnabled = true
        ScreenShield.shared.protectFromScreenRecording()
    }

    private func loadPortal() {
        guard let destination = resolvedPortalURL else {
            reportFirstLoad(success: false)
            return
        }
        webView.load(URLRequest(url: destination))
    }

    private var resolvedPortalURL: URL? {
        if let suppliedURL {
            return suppliedURL
        }
        guard let storedAddress = UserDefaults.standard.string(forKey: StorageKey.portalAddress) else {
            return nil
        }
        let trimmedAddress = storedAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedAddress.isEmpty else { return nil }
        return URL(string: trimmedAddress)
    }

    private func reportFirstLoad(success: Bool) {
        fallbackImageView.isHidden = success
        guard !didReportFirstLoad else { return }
        didReportFirstLoad = true
        onFirstPageLoaded?(success)
    }

    private func navigateBackOrDismiss() {
        if webView.canGoBack {
            webView.goBack()
        } else {
            closePortal()
        }
    }

    private func closePortal() {
        if let onDismiss {
            onDismiss()
        } else if let navigationController, navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }

    private func openOutsideApp(_ url: URL) {
        UIApplication.shared.open(url, options: [:]) { [weak self] success in
            Task { @MainActor [weak self] in
                self?.sendBrowserResult(success: success, url: url)
            }
        }
    }

    private func sendBrowserResult(success: Bool, url: URL) {
        let payload: [String: Any] = [
            "state": success ? "success" : "failed",
            "url": url.absoluteString
        ]
        dispatchJavaScriptEvent(named: "nativeOpenState", detail: payload)
    }

    private func dispatchJavaScriptEvent(named eventName: String, detail: [String: Any]) {
        guard JSONSerialization.isValidJSONObject(detail),
              let jsonData = try? JSONSerialization.data(withJSONObject: detail),
              let jsonText = String(data: jsonData, encoding: .utf8) else { return }
        let script = "window.dispatchEvent(new CustomEvent('\(eventName)', { detail: \(jsonText) }));"
        webView.evaluateJavaScript(script, completionHandler: nil)
    }

    private func beginPurchase(productID: String, orderReference: String) {
        guard !productID.isEmpty, !purchaseInProgress else { return }
        purchaseInProgress = true
        pendingOrderReference = orderReference
        showLoading(note: "Processing purchase...")

        StoreKitPurchaseManager.shared.purchase(productID: productID) { [weak self] result in
            guard let self else { return }
            self.purchaseInProgress = false
            self.hideLoading()

            switch result {
            case .success(let purchasedProductID):
                self.onPurchaseCompleted?(purchasedProductID, self.pendingOrderReference)
                self.dispatchJavaScriptEvent(
                    named: "nativePurchaseState",
                    detail: [
                        "state": "success",
                        "productId": purchasedProductID,
                        "orderCode": self.pendingOrderReference
                    ]
                )
            case .failure(let error):
                self.dispatchJavaScriptEvent(
                    named: "nativePurchaseState",
                    detail: [
                        "state": "failed",
                        "productId": productID,
                        "note": error.localizedDescription
                    ]
                )
                guard (error as? StoreKitPurchaseError) != .cancelled else { return }
                let note = (error as? StoreKitPurchaseError) == .productUnavailable
                    ? "Product is unavailable."
                    : error.localizedDescription
                self.showToast(title: "Purchase", note: note)
            }
        }
    }

    @objc private func handleBackGesture(_ gesture: UIScreenEdgePanGestureRecognizer) {
        guard gesture.state == .recognized else { return }
        navigateBackOrDismiss()
    }
}

extension SeedPortalViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation?) {
        pageLoadStartedAt = Date()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation?) {
        let elapsedMilliseconds = pageLoadStartedAt.map {
            Int(Date().timeIntervalSince($0) * 1_000)
        } ?? 0
        reportFirstLoad(success: true)
        onPageLoadMeasured?(elapsedMilliseconds)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation?, withError error: Error) {
        reportFirstLoad(success: false)
    }

    func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation?,
        withError error: Error
    ) {
        reportFirstLoad(success: false)
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url,
              let scheme = url.scheme?.lowercased() else {
            decisionHandler(.allow)
            return
        }
        let webSchemes = ["http", "https", "file", "about"]
        guard !webSchemes.contains(scheme) else {
            decisionHandler(.allow)
            return
        }
        openOutsideApp(url)
        decisionHandler(.cancel)
    }
}

extension SeedPortalViewController: WKUIDelegate {
    func webView(
        _ webView: WKWebView,
        requestMediaCapturePermissionFor origin: WKSecurityOrigin,
        initiatedByFrame frame: WKFrameInfo,
        type: WKMediaCaptureType,
        decisionHandler: @escaping (WKPermissionDecision) -> Void
    ) {
        decisionHandler(.prompt)
    }

    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        guard let url = navigationAction.request.url else { return nil }
        let address = url.absoluteString.lowercased()
        if url.scheme?.lowercased() == "itms-apps" || address.contains("apps.apple.com") {
            openOutsideApp(url)
        } else {
            webView.load(URLRequest(url: url))
        }
        return nil
    }
}

extension SeedPortalViewController: WKScriptMessageHandler {
    func userContentController(_ userContentController: WKUserContentController, didReceive note: WKScriptMessage) {
        switch note.name {
        case BridgeChannel.purchase:
            guard let payload = note.body as? [String: Any] else { return }
            let productID = payload["batchNo"] as? String ?? ""
            let orderReference = payload["orderCode"] as? String ?? ""
            beginPurchase(productID: productID, orderReference: orderReference)
        case BridgeChannel.close:
            closePortal()
        case BridgeChannel.browser:
            guard let payload = note.body as? [String: Any],
                  let address = payload["url"] as? String,
                  let url = URL(string: address) else { return }
            openOutsideApp(url)
        default:
            break
        }
    }
}

extension SeedPortalViewController: UIGestureRecognizerDelegate {
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        gestureRecognizer === backGesture
    }
}

private final class SeedWeakScriptRelay: NSObject, WKScriptMessageHandler {
    weak var delegate: WKScriptMessageHandler?

    init(delegate: WKScriptMessageHandler) {
        self.delegate = delegate
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive note: WKScriptMessage) {
        delegate?.userContentController(userContentController, didReceive: note)
    }
}
