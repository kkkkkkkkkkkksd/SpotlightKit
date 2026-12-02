import SwiftUI

/// A window-scoped modal presenter. UIKit supplies a true full-screen cross dissolve.
@MainActor
struct SpotlightPresentation<Content: View>: UIViewControllerRepresentable {
    let isPresented: Bool
    let animates: Bool
    let onPresent: () -> Void
    let onPresented: () -> Void
    let onDismiss: () -> Void
    @ViewBuilder let content: () -> Content

    func makeUIViewController(context: Context) -> Presenter {
        Presenter()
    }

    func updateUIViewController(_ presenter: Presenter, context: Context) {
        presenter.wantsPresentation = isPresented
        presenter.animates = animates
        presenter.onPresent = onPresent
        presenter.onPresented = onPresented
        presenter.onDismiss = onDismiss
        if isPresented { presenter.content = content() }
        // Presentation is a UIKit side effect, outside SwiftUI's current update.
        Task { @MainActor [weak presenter] in presenter?.synchronize() }
    }

    static func dismantleUIViewController(_ presenter: Presenter, coordinator: ()) {
        presenter.wantsPresentation = false
        presenter.tearDown()
    }

    final class Presenter: UIViewController {
        var wantsPresentation = false
        var animates = true
        var onPresent: (() -> Void)?
        var onPresented: (() -> Void)?
        var onDismiss: (() -> Void)?
        var content: Content?
        private var hosting: HostingController?
        private var transitioning = false
        private var isTornDown = false

        override func loadView() {
            view = UIView()
            view.backgroundColor = .clear
            view.isUserInteractionEnabled = false
        }

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            synchronize()
        }

        func synchronize() {
            guard !transitioning, !isTornDown else { return }
            guard wantsPresentation, let content else {
                dismissIfPresented()
                return
            }
            if let hosting {
                hosting.rootView = content
                return
            }
            guard view.window != nil, presentedViewController == nil else { return }
            let hosting = HostingController(rootView: content)
            hosting.view.backgroundColor = .clear
            hosting.modalPresentationStyle = .overFullScreen
            hosting.modalTransitionStyle = .crossDissolve
            hosting.isModalInPresentation = true
            hosting.onDismiss = { [weak self, weak hosting] in
                guard let hosting else { return }
                self?.didDismiss(hosting)
            }
            self.hosting = hosting
            transitioning = true
            onPresent?()
            present(hosting, animated: animates) { [weak self] in
                self?.transitioning = false
                self?.onPresented?()
                self?.synchronize()
            }
        }

        private func dismissIfPresented() {
            guard let hosting else { return }
            transitioning = true
            hosting.dismiss(animated: animates) { [weak self, weak hosting] in
                guard let hosting else { return }
                self?.didDismiss(hosting)
            }
        }

        func tearDown() {
            isTornDown = true
            guard let hosting else { return }
            // Keep the dismissal owner alive after SwiftUI removes the presentation anchor.
            hosting.dismiss(animated: false) { [self] in
                didDismiss(hosting)
            }
        }

        private func didDismiss(_ dismissed: HostingController) {
            guard hosting === dismissed else { return }
            hosting = nil
            transitioning = false
            wantsPresentation = false
            onDismiss?()
        }

        private final class HostingController: UIHostingController<Content> {
            var onDismiss: (() -> Void)?

            override func viewDidDisappear(_ animated: Bool) {
                super.viewDidDisappear(animated)
                if isBeingDismissed || presentingViewController == nil { onDismiss?() }
            }
        }
    }
}
