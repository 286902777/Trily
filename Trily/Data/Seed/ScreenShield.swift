import SnapKit
import SwiftUI
import UIKit

@MainActor
public final class ScreenShield {
    public static let shared = ScreenShield()

    private weak var protectedWindow: UIWindow?
    private var recordingObserver: NSObjectProtocol?
    private var recordingOverlay: UIVisualEffectView?
    private var blockingNote = "Screen recording not allowed"

    private init() {}

    deinit {
        if let recordingObserver {
            NotificationCenter.default.removeObserver(recordingObserver)
        }
    }

    public func protect(window: UIWindow) {
        protectedWindow = window
        window.setScreenCaptureProtection()
    }

    public func protect(view: UIView) {
        view.setScreenCaptureProtection()
    }

    public func protectFromScreenRecording(_ blockingScreenNote: String? = nil) {
        if let blockingScreenNote, !blockingScreenNote.isEmpty {
            blockingNote = blockingScreenNote
        }

        guard recordingObserver == nil else {
            updateRecordingOverlay()
            return
        }

        recordingObserver = NotificationCenter.default.addObserver(
            forName: UIScreen.capturedDidChangeNotification,
            object: UIScreen.main,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.updateRecordingOverlay()
            }
        }

        updateRecordingOverlay()
    }

    public func stopProtectingFromScreenRecording() {
        if let recordingObserver {
            NotificationCenter.default.removeObserver(recordingObserver)
            self.recordingObserver = nil
        }
        removeRecordingOverlay()
    }

    private func updateRecordingOverlay() {
        UIScreen.main.isCaptured ? showRecordingOverlay() : removeRecordingOverlay()
    }

    private func showRecordingOverlay() {
        guard recordingOverlay == nil, let window = activeWindow else { return }

        let overlay = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterialDark))
        overlay.accessibilityIdentifier = "screenRecordingOverlay"

        let noteLabel = UILabel()
        noteLabel.text = blockingNote
        noteLabel.textAlignment = .center
        noteLabel.numberOfLines = 0
        noteLabel.font = .systemFont(ofSize: 20, weight: .bold)
        noteLabel.textColor = .white

        overlay.contentView.addSubview(noteLabel)
        window.addSubview(overlay)

        overlay.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        noteLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview().offset(24)
            make.trailing.lessThanOrEqualToSuperview().offset(-24)
        }

        recordingOverlay = overlay
    }

    private func removeRecordingOverlay() {
        recordingOverlay?.removeFromSuperview()
        recordingOverlay = nil
    }

    private var activeWindow: UIWindow? {
        if let protectedWindow {
            return protectedWindow
        }

        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0.activationState == .foregroundActive }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
    }
}

public extension UIView {
    func setScreenCaptureProtection() {
        guard !isScreenCaptureProtected else { return }

        guard superview != nil else {
            subviews.forEach { $0.setScreenCaptureProtection() }
            return
        }

        let secureField = UITextField(frame: bounds)
        secureField.tag = ScreenCaptureProtectionTag.value
        secureField.backgroundColor = .clear
        secureField.isSecureTextEntry = true
        secureField.isUserInteractionEnabled = false

        insertSubview(secureField, at: 0)
        secureField.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        guard let superlayer = layer.superlayer,
              let secureLayer = secureField.layer.sublayers?.last else {
            secureField.removeFromSuperview()
            return
        }

        superlayer.addSublayer(secureField.layer)
        secureLayer.addSublayer(layer)
    }

    private var isScreenCaptureProtected: Bool {
        viewWithTag(ScreenCaptureProtectionTag.value) is UITextField
    }
}

private enum ScreenCaptureProtectionTag {
    static let value = 54_321
}

public struct ProtectScreenshot: ViewModifier {
    public init() {}

    public func body(content: Content) -> some View {
        ScreenshotProtectView(content: content)
    }
}

public extension View {
    func protectScreenshot() -> some View {
        modifier(ProtectScreenshot())
    }
}

private struct ScreenshotProtectView<Content: View>: UIViewControllerRepresentable {
    let content: Content

    func makeUIViewController(context: Context) -> ScreenshotProtectingHostingViewController {
        ScreenshotProtectingHostingViewController(content: content)
    }

    func updateUIViewController(
        _ viewController: ScreenshotProtectingHostingViewController,
        context: Context
    ) {
        viewController.update(content: content)
    }
}

@MainActor
private final class ScreenshotProtectingHostingViewController: UIViewController {
    private let protectedView = ScreenshotProtectingView()
    private let hostingController: UIHostingController<AnyView>

    init<Content: View>(content: Content) {
        hostingController = UIHostingController(rootView: AnyView(content))
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is unavailable")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        addChild(hostingController)
        view.addSubview(protectedView)
        protectedView.setContentView(hostingController.view)
        hostingController.didMove(toParent: self)

        protectedView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    func update<Content: View>(content: Content) {
        hostingController.rootView = AnyView(content)
    }
}

@MainActor
public final class ScreenshotProtectingView: UIView {
    private let secureTextField = UITextField()
    private weak var contentView: UIView?

    public override init(frame: CGRect) {
        super.init(frame: frame)
        configureSecureContainer()
    }

    public convenience init(contentView: UIView) {
        self.init(frame: .zero)
        setContentView(contentView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is unavailable")
    }

    public func setContentView(_ contentView: UIView) {
        self.contentView?.removeFromSuperview()
        self.contentView = contentView

        let container = secureContainer ?? self
        container.addSubview(contentView)
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func configureSecureContainer() {
        secureTextField.backgroundColor = .clear
        secureTextField.borderStyle = .none
        secureTextField.isSecureTextEntry = true
        secureTextField.isUserInteractionEnabled = true
        secureTextField.tintColor = .clear

        addSubview(secureTextField)
        secureTextField.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        secureTextField.layoutIfNeeded()
    }

    private var secureContainer: UIView? {
        findSecureCanvas(in: secureTextField)
    }

    private func findSecureCanvas(in view: UIView) -> UIView? {
        for subview in view.subviews {
            let className = String(describing: type(of: subview))
            if className.contains("CanvasView") || className.contains("ContentView") {
                return subview
            }
            if let result = findSecureCanvas(in: subview) {
                return result
            }
        }
        return nil
    }
}
