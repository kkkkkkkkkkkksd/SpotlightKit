import SwiftUI

/// Crosses independent UIHostingController trees using a window-scoped UIKit probe.
@MainActor
struct SpotlightTargetBridge: UIViewRepresentable {
    let target: AnyHashable
    let controller: SpotlightController
    let shape: SpotlightHighlightShape?
    let highlightPadding: CGFloat?
    let prepare: (() -> Void)?

    func makeUIView(context: Context) -> SpotlightTargetProbe { SpotlightTargetProbe() }

    func updateUIView(_ view: SpotlightTargetProbe, context: Context) {
        if let previous = view.controller, previous !== controller {
            let id = view.registrationID
            Task { @MainActor in previous.removeBridgedTarget(id) }
        }
        view.controller = controller
        view.target = target
        view.shape = shape
        view.highlightPadding = highlightPadding
        view.prepare = prepare
        view.publishAfterLayout()
    }

    static func dismantleUIView(_ view: SpotlightTargetProbe, coordinator: ()) {
        view.pendingUpdate?.cancel()
        let controller = view.controller
        let id = view.registrationID
        view.controller = nil
        Task { @MainActor in controller?.removeBridgedTarget(id) }
    }
}

final class SpotlightTargetProbe: UIView {
    let registrationID = UUID()
    weak var controller: SpotlightController?
    var target: AnyHashable = ""
    var shape: SpotlightHighlightShape?
    var highlightPadding: CGFloat?
    var prepare: (() -> Void)?
    var pendingUpdate: Task<Void, Never>?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        publishAfterLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        publishAfterLayout()
    }

    func publishAfterLayout() {
        pendingUpdate?.cancel()
        pendingUpdate = Task { @MainActor [weak self] in
            guard !Task.isCancelled, let self, let controller else { return }
            guard let window else {
                controller.removeBridgedTarget(registrationID)
                return
            }
            controller.registerBridgedTarget(SpotlightBridgedTarget(
                view: self, target: target, shape: shape, highlightPadding: highlightPadding,
                windowID: ObjectIdentifier(window), frame: convert(bounds, to: window)
            ), id: registrationID)
        }
    }
}

struct SpotlightBridgedTarget {
    weak var view: SpotlightTargetProbe?
    let target: AnyHashable
    let shape: SpotlightHighlightShape?
    let highlightPadding: CGFloat?
    let windowID: ObjectIdentifier
    let frame: CGRect

    func hasSameGeometry(as other: Self) -> Bool {
        target == other.target && shape == other.shape && highlightPadding == other.highlightPadding
            && windowID == other.windowID && frame == other.frame
    }
}
