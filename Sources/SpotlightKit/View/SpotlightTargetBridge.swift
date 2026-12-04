import SwiftUI

/// Crosses independent UIHostingController trees using a window-scoped UIKit probe.
@MainActor
struct SpotlightTargetBridge: UIViewRepresentable {
    let target: AnyHashable
    let controller: SpotlightController
    let shape: SpotlightHighlightShape?
    let highlightPadding: SpotlightHighlightPadding?
    let prepare: (() -> Void)?

    func makeUIView(context: Context) -> SpotlightTargetProbe { SpotlightTargetProbe() }

    func updateUIView(_ view: SpotlightTargetProbe, context: Context) {
        view.configure(
            target: target,
            controller: controller,
            shape: shape,
            highlightPadding: highlightPadding,
            prepare: prepare
        )
    }

    static func dismantleUIView(_ view: SpotlightTargetProbe, coordinator: ()) {
        view.pendingUpdate?.cancel()
        let controller = view.controller
        let id = view.registrationID
        view.controller = nil
        Task { @MainActor in controller?.removeBridgedTarget(id) }
    }
}

class SpotlightTargetProbe: UIView {
    let registrationID = UUID()
    let scrollTarget = SpotlightScrollTarget()
    weak var controller: SpotlightController?
    var target: AnyHashable = ""
    var shape: SpotlightHighlightShape?
    var highlightPadding: SpotlightHighlightPadding?
    var prepare: (() -> Void)?
    var pendingUpdate: Task<Void, Never>?

    private weak var configuredController: SpotlightController?
    var registrationController: SpotlightController? { configuredController }
    var measuredView: UIView? { self }

    func visibleFrame(in window: UIWindow, hostFrame: CGRect) -> CGRect? {
        SpotlightUIKit.frame(of: self, in: window)?.intersection(hostFrame)
    }

    func configure(
        target: AnyHashable,
        controller: SpotlightController?,
        shape: SpotlightHighlightShape?,
        highlightPadding: SpotlightHighlightPadding?,
        prepare: (() -> Void)?
    ) {
        configuredController = controller
        self.target = target
        self.shape = shape
        self.highlightPadding = highlightPadding
        self.prepare = prepare
        publishAfterLayout()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        publishAfterLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        publishAfterLayout()
    }

    private func measure(in window: UIWindow) -> SpotlightBridgedTarget? {
        guard let view = measuredView, view.window === window else { return nil }
        scrollTarget.view = view
        return SpotlightBridgedTarget(
            view: self,
            target: target,
            shape: shape,
            highlightPadding: highlightPadding,
            windowID: ObjectIdentifier(window),
            frame: view.convert(view.bounds, to: window)
        )
    }

    func publishAfterLayout() {
        pendingUpdate?.cancel()
        let id = registrationID
        pendingUpdate = Task { @MainActor [weak self, weak previous = controller] in
            guard !Task.isCancelled else { return }
            guard let self, let window, let measurement = measure(in: window),
                  let controller = registrationController else {
                previous?.removeBridgedTarget(id)
                self?.controller = nil
                return
            }
            if previous !== controller { previous?.removeBridgedTarget(id) }
            self.controller = controller
            controller.registerBridgedTarget(measurement, id: registrationID)
        }
    }
}

struct SpotlightBridgedTarget {
    weak var view: SpotlightTargetProbe?
    let target: AnyHashable
    let shape: SpotlightHighlightShape?
    let highlightPadding: SpotlightHighlightPadding?
    let windowID: ObjectIdentifier
    let frame: CGRect

    func hasSameGeometry(as other: Self) -> Bool {
        target == other.target && shape == other.shape && highlightPadding == other.highlightPadding
            && windowID == other.windowID && frame == other.frame
    }
}
