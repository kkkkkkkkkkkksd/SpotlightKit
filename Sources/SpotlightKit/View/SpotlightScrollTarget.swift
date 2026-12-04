import SwiftUI

/// Owns automatic scrolling so completion means the scroll view actually stopped.
@MainActor
final class SpotlightScrollTarget {
    weak var view: UIView?

    func reveal(duration: TimeInterval, curve: UIView.AnimationCurve = .easeInOut) async {
        guard let view, let scroll = view.enclosingScrollView else { return }
        let frame = view.convert(view.bounds, to: scroll)
        let offset = scroll.centeredOffset(for: frame)
        guard offset != scroll.contentOffset else { return }
        guard duration > 0 else {
            scroll.setContentOffset(offset, animated: false)
            return
        }
        let animator = UIViewPropertyAnimator(duration: duration, curve: curve) {
            scroll.contentOffset = offset
            scroll.layoutIfNeeded()
        }
        await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                guard !Task.isCancelled else {
                    continuation.resume()
                    return
                }
                animator.addCompletion { _ in continuation.resume() }
                animator.startAnimation()
            }
        } onCancel: {
            Task { @MainActor in
                guard animator.state == .active else { return }
                animator.stopAnimation(false)
                animator.finishAnimation(at: .current)
            }
        }
    }
}

private extension UIView {
    var enclosingScrollView: UIScrollView? {
        var ancestor = superview
        while let view = ancestor {
            if let scroll = view as? UIScrollView { return scroll }
            ancestor = view.superview
        }
        return nil
    }
}

private extension UIScrollView {
    func centeredOffset(for target: CGRect) -> CGPoint {
        let insets = adjustedContentInset

        func offset(center: CGFloat, visible: CGFloat, content: CGFloat, startInset: CGFloat, current: CGFloat) -> CGFloat {
            guard content > visible else { return current }
            let centered = center - visible / 2
            return min(max(0, centered), content - visible) - startInset
        }

        return CGPoint(
            x: offset(center: target.midX, visible: bounds.width - insets.left - insets.right, content: contentSize.width,
                      startInset: insets.left, current: contentOffset.x),
            y: offset(center: target.midY, visible: bounds.height - insets.top - insets.bottom, content: contentSize.height,
                      startInset: insets.top, current: contentOffset.y)
        )
    }
}

@MainActor
struct SpotlightTargetModifier: ViewModifier {
    let target: AnyHashable
    let shape: SpotlightHighlightShape?
    let highlightPadding: SpotlightHighlightPadding?
    let prepare: (() -> Void)?
    @State private var scrollTarget = SpotlightScrollTarget()

    func body(content: Content) -> some View {
        content
            .background(ScrollProbe(target: scrollTarget).allowsHitTesting(false))
            .anchorPreference(key: SpotlightPreferenceKey.self, value: .bounds) {
                [target: [SpotlightAnchor(anchor: $0, shape: shape, highlightPadding: highlightPadding,
                                          prepare: prepare, scrollTarget: scrollTarget)]]
            }
            .id(SpotlightScrollID(id: target))
    }

    private struct ScrollProbe: UIViewRepresentable {
        let target: SpotlightScrollTarget
        func makeUIView(context: Context) -> UIView {
            let view = UIView()
            view.isUserInteractionEnabled = false
            target.view = view
            return view
        }
        func updateUIView(_ view: UIView, context: Context) { target.view = view }
    }
}
