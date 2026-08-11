import SnapKit
import UIKit
import WebKit

@MainActor
final class TrilyWebPageViewController: UIViewController {
    private let pageTitle: String
    private let url: URL

    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let navigationBar = AppNavigationBar()
    private let webView = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
    private let progressView = UIProgressView(progressViewStyle: .bar)
    private var progressObservation: NSKeyValueObservation?

    init(title: String, url: URL) {
        self.pageTitle = title
        self.url = url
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
        setupView()
        loadPage()
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupNavigation()
        setupWebView()
        setupProgressView()
    }

    private func setupBackground() {
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true

        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupNavigation() {
        navigationBar.configure(
            title: pageTitle,
            showsBackButton: true,
            style: .darkTitle,
            onBack: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        )

        view.addSubview(navigationBar)
        navigationBar.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
        }
    }

    private func setupWebView() {
        webView.navigationDelegate = self
        webView.backgroundColor = .clear
        webView.isOpaque = false
        webView.scrollView.backgroundColor = .clear
        webView.layer.cornerRadius = 18
        webView.layer.masksToBounds = true
        progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
            Task { @MainActor in
                self?.progressView.progress = Float(webView.estimatedProgress)
                self?.progressView.isHidden = webView.estimatedProgress >= 1
            }
        }

        view.addSubview(webView)
        webView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(20)
            make.top.equalTo(navigationBar.snp.bottom).offset(18)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-20)
        }
    }

    private func setupProgressView() {
        progressView.progressTintColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        progressView.trackTintColor = UIColor.white.withAlphaComponent(0.18)

        view.addSubview(progressView)
        progressView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(webView)
            make.top.equalTo(webView)
            make.height.equalTo(2)
        }
    }

    private func loadPage() {
        webView.load(URLRequest(url: url))
    }
}

extension TrilyWebPageViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation?) {
        progressView.isHidden = true
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation?, withError error: Error) {
        showToast(title: pageTitle, note: "Page failed to load.")
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation?, withError error: Error) {
        showToast(title: pageTitle, note: "Page failed to load.")
    }
}
