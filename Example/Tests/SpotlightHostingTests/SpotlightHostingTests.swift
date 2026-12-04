import XCTest
import SwiftUI
@testable import SpotlightKit

private enum Target: String, SpotlightTarget { case first, second, native, island }

/// Exercises actual SwiftUI preferences, cover presentation and dismissal on an iOS window.
@MainActor
final class SpotlightHostingTests: XCTestCase {

    func testSwiftUITabRejectsLateStartAndCanRetryOnAppearance() async {
        let controller = SpotlightController(store: .ephemeral, behavior: .init(requiresVisibleScreen: true))
        let sequence = SpotlightSequence(id: "load") { SpotlightStep(target: Target.first) }
        let cancelled = expectation(description: "Leaving Home cancels pending target preparation")
        let homeAppeared = expectation(description: "Home appeared")
        let settingsAppeared = expectation(description: "Settings appeared")
        let returned = expectation(description: "Home can retry from onAppear")
        var appearances = 0

        func tabs(selected: Int) -> some View {
            TabView(selection: .constant(selected)) {
                Text("Home")
                    .spotlight(controller)
                    .onAppear {
                        appearances += 1
                        XCTAssertFalse(controller.isActive)
                        XCTAssertTrue(controller.start(sequence, onFinish: { reason in
                            if appearances == 1 {
                                XCTAssertEqual(reason, .cancelled)
                                cancelled.fulfill()
                            }
                        }))
                        (appearances == 1 ? homeAppeared : returned).fulfill()
                    }
                    .tabItem { Text("Home") }.tag(0)
                Text("Settings")
                    .onAppear { settingsAppeared.fulfill() }
                    .tabItem { Text("Settings") }.tag(1)
            }
        }

        XCTAssertFalse(controller.start(sequence))
        let window = makeWindow()
        let host = UIHostingController(rootView: tabs(selected: 0))
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil }
        await fulfillment(of: [homeAppeared], timeout: 5)
        host.rootView = tabs(selected: 1)
        await fulfillment(of: [settingsAppeared, cancelled], timeout: 5)
        XCTAssertFalse(controller.start(sequence))
        host.rootView = tabs(selected: 0)
        await fulfillment(of: [returned], timeout: 5)
        controller.cancel()
    }

    func testUIKitTabRejectsLateStartAndCanRetryOnAppearance() async {
        let controller = SpotlightController(store: .ephemeral, behavior: .init(requiresVisibleScreen: true))
        let sequence = SpotlightSequence(id: "load") { SpotlightStep(target: Target.native) }
        let home = AppearanceObserver()
        home.spotlight(controller)
        let appeared = expectation(description: "Home reached viewDidAppear")
        let cancelled = expectation(description: "Hidden Home cancels pending target preparation")
        home.onAppear = {
            XCTAssertTrue(controller.start(sequence, onFinish: { reason in
                XCTAssertEqual(reason, .cancelled)
                cancelled.fulfill()
            }))
            appeared.fulfill()
        }
        let tabs = UITabBarController()
        tabs.viewControllers = [home, UIViewController()]
        XCTAssertFalse(controller.start(sequence))
        let window = makeWindow()
        window.rootViewController = tabs
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil }
        await fulfillment(of: [appeared], timeout: 5)

        tabs.selectedIndex = 1
        await fulfillment(of: [cancelled], timeout: 5)
        XCTAssertFalse(controller.start(sequence))
        let returned = expectation(description: "Home can retry from viewDidAppear")
        home.onAppear = {
            XCTAssertFalse(controller.isActive)
            XCTAssertTrue(controller.start(sequence))
            returned.fulfill()
        }
        tabs.selectedIndex = 0
        await fulfillment(of: [returned], timeout: 5)
        controller.cancel()
    }

    func testAutomaticScrollReturnsAtFinalPosition() async throws {
        let window = makeWindow()
        let host = UIViewController()
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil }
        let scroll = UIScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 500))
        scroll.contentInsetAdjustmentBehavior = .never
        scroll.contentSize = CGSize(width: 320, height: 1400)
        let marker = UIView(frame: CGRect(x: 20, y: 1000, width: 200, height: 60))
        scroll.addSubview(marker)
        host.view.addSubview(scroll)
        let target = SpotlightScrollTarget()
        target.view = marker
        await target.reveal(duration: 0.25)
        XCTAssertEqual(scroll.contentOffset.y, 780, accuracy: 1)
        XCTAssertEqual(scroll.layer.presentation()?.bounds.origin.y ?? scroll.bounds.origin.y, 780, accuracy: 1)
        XCTAssertEqual(marker.convert(marker.bounds, to: host.view).midY, 250, accuracy: 1)
        // Repeating the request must complete even when no movement is needed.
        await target.reveal(duration: 0.25)
        XCTAssertEqual(scroll.contentOffset.y, 780, accuracy: 1)
    }

    func testScrollStopsAtContentEdgesWithAsymmetricInsets() async {
        let scroll = UIScrollView(frame: CGRect(x: 0, y: 0, width: 200, height: 300))
        scroll.contentInsetAdjustmentBehavior = .never
        scroll.contentInset = UIEdgeInsets(top: 11, left: 7, bottom: 23, right: 19)
        scroll.contentSize = CGSize(width: 600, height: 800)
        let marker = UIView(frame: CGRect(x: 595, y: 0, width: 5, height: 5))
        scroll.addSubview(marker)
        let target = SpotlightScrollTarget()
        target.view = marker

        await target.reveal(duration: 0)
        XCTAssertEqual(scroll.contentOffset, CGPoint(x: 419, y: -11))

        marker.frame.origin = CGPoint(x: 0, y: 795)
        await target.reveal(duration: 0)
        XCTAssertEqual(scroll.contentOffset, CGPoint(x: -7, y: 523))
    }

    func testSystemDismissalNotifiesOnceAndAllowsRestart() async throws {
        let revealed = expectation(description: "Overlay appears")
        let dismissed = expectation(description: "System dismissal cancels scenario")
        let controller = SpotlightController(store: .ephemeral)
        let window = makeWindow()
        let host = UIHostingController(rootView:
            Text("Target").frame(width: 160, height: 60)
                .spotlightTarget(Target.first)
                .spotlight(controller)
        )
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { controller.cancel(); window.isHidden = true; window.rootViewController = nil }
        let scenario = SpotlightSequence(id: "system-dismissal") { SpotlightStep(target: Target.first) }
        var exits: [SpotlightFinishReason] = []
        controller.start(scenario, onEvent: { event in
            if case .opened = event { revealed.fulfill() }
        }, onFinish: { reason in
            exits.append(reason)
            dismissed.fulfill()
        })
        await fulfillment(of: [revealed], timeout: 8)
        let presented = try XCTUnwrap(host.presentedViewController)
        if let transition = presented.transitionCoordinator {
            await withCheckedContinuation { continuation in
                transition.animate(alongsideTransition: nil) { _ in continuation.resume() }
            }
        }
        await withCheckedContinuation { continuation in
            presented.dismiss(animated: true) { continuation.resume() }
        }
        await fulfillment(of: [dismissed], timeout: 8)
        XCTAssertEqual(exits, [.cancelled])
        XCTAssertNil(host.presentedViewController)
        XCTAssertTrue(controller.start(scenario))
    }

    func testOverlayUsesPresentationSafeAreaWithoutSourceWindow() async throws {
        let measured = expectation(description: "Overlay laid out in presentation safe area")
        let controller = SpotlightController(store: .ephemeral)
        controller.start(SpotlightSequence(id: "safe-area") {
            SpotlightStep(target: Target.first)
        })
        controller.updateTarget(
            SpotlightLayout.target(rect: CGRect(x: 40, y: 200, width: 100, height: 40), shape: .capsule, highlightPadding: 0),
            token: controller.stepToken
        )
        controller.targetPreparationDidComplete(token: controller.stepToken)
        var overlayFrame: CGRect?
        let window = makeWindow()
        let host = UIHostingController(rootView:
            SpotlightOverlayView(controller: controller, style: .default, tip: { _ in
                Text("Explanation")
            }, overlayContent: { _ in
                VStack {
                    Color.red.frame(height: 44)
                        .background {
                            GeometryReader { geometry in
                                Color.clear.onSpotlightValueChange(of: geometry.frame(in: .global), initial: true) { frame in
                                    guard frame.width > 0, overlayFrame == nil else { return }
                                    overlayFrame = frame
                                    measured.fulfill()
                                }
                            }
                        }
                    Spacer()
                }
            })
        )
        host.additionalSafeAreaInsets = UIEdgeInsets(top: 31, left: 0, bottom: 23, right: 0)
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { controller.cancel(); window.isHidden = true; window.rootViewController = nil }
        await fulfillment(of: [measured], timeout: 8)
        XCTAssertGreaterThan(host.view.safeAreaInsets.top, 0)
        XCTAssertEqual(try XCTUnwrap(overlayFrame).minY, host.view.safeAreaInsets.top, accuracy: 1)
    }

    func testWrapperPreservesControllerAndObservationUntilViewIdentityChanges() async throws {
        let firstRender = expectation(description: "Initial wrapper installed")
        let secondRender = expectation(description: "Parent recreates child view")
        let newIdentity = expectation(description: "New view identity creates a controller")
        let indexUpdated = expectation(description: "Controller state updates the view")
        var controllers: [Int: SpotlightController] = [:]
        let onRead: (Int, SpotlightController) -> Void = { render, controller in
            controllers[render] = controller
            switch render {
            case 0: firstRender.fulfill()
            case 1: secondRender.fulfill()
            default: newIdentity.fulfill()
            }
        }
        func content(render: Int, identity: Int) -> some View {
            WrapperLifecycleView(render: render, onRead: onRead, onIndexChange: { index in
                XCTAssertEqual(index, 1)
                indexUpdated.fulfill()
            }).id(identity)
        }
        let window = makeWindow()
        let host = UIHostingController(rootView: content(render: 0, identity: 0))
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil }
        await fulfillment(of: [firstRender], timeout: 8)
        let first = try XCTUnwrap(controllers[0])
        first.start(SpotlightSequence(id: "ownership") {
            SpotlightStep(target: Target.first)
            SpotlightStep(target: Target.second)
        })
        first.advance()
        await fulfillment(of: [indexUpdated], timeout: 8)
        host.rootView = content(render: 1, identity: 0)
        await fulfillment(of: [secondRender], timeout: 8)
        XCTAssertTrue(controllers[1] === first)
        XCTAssertEqual(controllers[1]?.currentIndex, 1)
        XCTAssertTrue(controllers[1]?.isActive == true)
        host.rootView = content(render: 2, identity: 1)
        await fulfillment(of: [newIdentity], timeout: 8)
        XCTAssertFalse(controllers[2] === first)
        XCTAssertFalse(try XCTUnwrap(controllers[2]).isActive)
    }

    func testIndependentHostingTreesShareAGroupedTargetAndPreparation() async throws {
        let revealed = expectation(description: "Target crosses hosting boundary")
        let prepared = expectation(description: "Custom container prepared")
        let controller = SpotlightController(store: .ephemeral)
        let window = makeWindow()
        let host = UIHostingController(rootView:
            VStack(spacing: 20) {
                Text("Regular SwiftUI target")
                    .frame(width: 160, height: 60)
                    .spotlightTarget(Target.island)
                IndependentTargetHost(controller: controller, prepare: { prepared.fulfill() })
                    .frame(width: 160, height: 60)
                IndependentTargetHost(controller: controller, prepare: { prepared.fulfill() })
                    .frame(width: 160, height: 60)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .spotlight(controller)
        )
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { controller.cancel(); window.isHidden = true; window.rootViewController = nil }
        controller.start(SpotlightSequence(id: "independent-hosts") {
            SpotlightStep(target: Target.island, message: "Two cells in one group", highlightPadding: 0)
        }, onEvent: { event in
            if case .opened = event { revealed.fulfill() }
        })
        await fulfillment(of: [revealed, prepared], timeout: 8)
        let frame = try XCTUnwrap(controller.resolvedTarget).frame
        XCTAssertEqual(frame.width, 160, accuracy: 1)
        XCTAssertEqual(frame.height, 220, accuracy: 1)
        XCTAssertEqual(controller.bridgedTargets(for: Target.island, in: window).count, 2)
    }

    func testRealHostRevealsRepeatedTargetStepsAndCompletesAfterDismissal() async throws {
        let first = expectation(description: "First step rendered")
        let second = expectation(description: "Repeated target rendered")
        let finished = expectation(description: "Cover dismissed before completion")
        let controller = SpotlightController(store: .ephemeral)
        let window = makeWindow()
        let host = UIHostingController(rootView:
            VStack {
                Text("Calendar").frame(width: 160, height: 60).background(.blue)
                    .spotlightTarget(Target.first, shape: .roundedRectangle(cornerRadius: 12))
                Spacer()
            }
            .padding(.top, 40)
            .spotlight(controller)
        )
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { controller.cancel(); window.isHidden = true; window.rootViewController = nil }
        controller.start(SpotlightSequence(id: "hosting") {
            SpotlightStep(id: "one", target: Target.first, message: "First explanation")
            SpotlightStep(id: "two", target: Target.first, message: "Another explanation")
        }, onEvent: { event in
            if case let .opened(step) = event {
                if step.id == AnyHashable("one") { first.fulfill() }
                if step.id == AnyHashable("two") { second.fulfill() }
            }
        }, onFinish: { reason in
            XCTAssertEqual(reason, .completed)
            XCTAssertNil(host.presentedViewController)
            finished.fulfill()
        })
        await fulfillment(of: [first], timeout: 8)
        XCTAssertNotNil(controller.resolvedTarget)
        XCTAssertEqual(host.presentedViewController?.modalPresentationStyle, .overFullScreen)
        XCTAssertEqual(host.presentedViewController?.modalTransitionStyle, .crossDissolve)
        XCTAssertNil(host.presentedViewController?.transitioningDelegate, "Keep the native UIKit transition")
        XCTAssertEqual(try XCTUnwrap(controller.resolvedTarget).frame.width, 176, accuracy: 1)
        controller.advance()
        await fulfillment(of: [second], timeout: 8)
        controller.finish()
        await fulfillment(of: [finished], timeout: 8)
        XCTAssertFalse(controller.isActive)
    }

    func testEveryTransitionCompletesWithoutAnimation() async throws {
        for transition in SpotlightStyleToken.CutoutTransition.allCases {
            let first = expectation(description: "First tip: \(transition)")
            let second = expectation(description: "Second tip: \(transition)")
            let finished = expectation(description: "Dismissed: \(transition)")
            let controller = SpotlightController(style: .init(transition: transition, motion: .none), store: .ephemeral)
            let window = makeWindow()
            let host = UIHostingController(rootView:
                VStack {
                    Text("First").spotlightTarget(Target.first)
                    Spacer()
                    Text("Second").spotlightTarget(Target.second)
                }.spotlight(controller)
            )
            window.rootViewController = host
            window.makeKeyAndVisible()
            defer { controller.cancel(); window.isHidden = true; window.rootViewController = nil }
            controller.start(SpotlightSequence(id: "no-animation") {
                SpotlightStep(target: Target.first, message: "First")
                SpotlightStep(target: Target.second, message: "Second")
            }, onEvent: { event in
                if case let .opened(step) = event {
                    if step.target as? Target == .first { first.fulfill() }
                    else { second.fulfill() }
                }
            }, onFinish: { reason in
                XCTAssertEqual(reason, .completed)
                XCTAssertNil(host.presentedViewController)
                finished.fulfill()
            })
            await fulfillment(of: [first], timeout: 8)
            controller.advance()
            await fulfillment(of: [second], timeout: 8)
            controller.finish()
            await fulfillment(of: [finished], timeout: 8)
        }
    }

    func testOwnerTokenColorsReachBackdropAndDefaultTip() async throws {
        let revealed = expectation(description: "Styled tip ready")
        let style = SpotlightStyleToken(
            backdrop: .init(color: Color(red: 1, green: 0, blue: 0), opacity: 1),
            motion: .none,
            tip: .init(background: Color(red: 0, green: 1, blue: 0), shadow: .init(color: .clear)),
            highlightPadding: 0,
            tipPlacement: .below
        )
        let controller = SpotlightController(style: style, store: .ephemeral)
        let window = makeWindow()
        let host = UIHostingController(rootView:
            VStack {
                Text("Target").frame(width: 100, height: 60).spotlightTarget(Target.first)
                Spacer()
            }
            .padding(.top, 100)
            .frame(maxWidth: .infinity)
            .background(.white)
            .spotlight(controller)
        )
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { controller.cancel(); window.isHidden = true; window.rootViewController = nil }
        controller.start(SpotlightSequence(id: "token-colors") {
            SpotlightStep(target: Target.first, message: "Styled explanation")
        }, onEvent: { if case .opened = $0 { revealed.fulfill() } })
        await fulfillment(of: [revealed], timeout: 8)
        let target = try XCTUnwrap(controller.resolvedTarget).frame
        window.layoutIfNeeded()
        let image = UIGraphicsImageRenderer(bounds: window.bounds).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let backdrop = try pixel(in: image, at: CGPoint(x: 4, y: window.bounds.midY))
        let tip = try pixel(in: image, at: CGPoint(x: window.bounds.midX, y: target.maxY + 16))
        XCTAssertGreaterThan(backdrop[0], 240)
        XCTAssertLessThan(backdrop[1], 15)
        XCTAssertLessThan(backdrop[2], 15)
        XCTAssertLessThan(tip[0], 15)
        XCTAssertGreaterThan(tip[1], 240)
        XCTAssertLessThan(tip[2], 15)
        let attachment = XCTAttachment(image: image)
        attachment.name = "Owner token colors"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func pixel(in image: UIImage, at point: CGPoint) throws -> [UInt8] {
        let cgImage = try XCTUnwrap(image.cgImage)
        let rect = CGRect(x: floor(point.x * image.scale), y: floor(point.y * image.scale), width: 1, height: 1)
        let sample = try XCTUnwrap(cgImage.cropping(to: rect))
        var bytes = [UInt8](repeating: 0, count: 4)
        try bytes.withUnsafeMutableBytes { buffer in
            let context = try XCTUnwrap(CGContext(data: buffer.baseAddress, width: 1, height: 1,
                bitsPerComponent: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            context.draw(sample, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        }
        return bytes
    }

    func testNativeViewsFormOneHighlightAndPrepareTheStep() async throws {
        let controller = SpotlightController(store: .ephemeral)
        let window = makeWindow()
        let host = UIHostingController(rootView: Color.white.frame(width: 20, height: 20).spotlight(controller))
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { controller.cancel(); window.isHidden = true; window.rootViewController = nil }

        let prepared = expectation(description: "Native target prepared")
        let opened = expectation(description: "Grouped native views highlighted")
        let first = UIButton(frame: CGRect(x: 24, y: 120, width: 40, height: 35))
        let marked: UIButton = first.spotlightTarget(Target.native, in: controller, highlightPadding: 0) {
            prepared.fulfill()
        }
        XCTAssertTrue(marked === first)
        let second = UIView(frame: CGRect(x: 80, y: 180, width: 60, height: 40))
        second.spotlightTarget(Target.native, in: controller, highlightPadding: 0)
        controller.start(SpotlightSequence(id: "native.group") {
            SpotlightStep(target: Target.native)
        }, onEvent: { event in
            if case .opened = event { opened.fulfill() }
        })
        XCTAssertNil(controller.resolvedTarget)
        window.addSubview(first)
        window.addSubview(second)
        await fulfillment(of: [prepared, opened], timeout: 8)
        XCTAssertEqual(controller.resolvedTarget?.frame, first.frame.union(second.frame))
    }

    func testNativeControllerPresentsAndFinishesWithoutSwiftUIRoot() async throws {
        let controller = SpotlightController(store: .ephemeral)
        let root = UIViewController()
        let window = makeWindow()
        window.rootViewController = root
        window.makeKeyAndVisible()
        defer { controller.cancel(); window.isHidden = true; window.rootViewController = nil }

        let target = UIButton(frame: CGRect(x: 18, y: 120, width: 82, height: 40))
            .spotlightTarget(Target.native, highlightPadding: 0)
        root.view.addSubview(target)
        let tipVisible = expectation(description: "UIKit host displayed its custom tip")
        root.spotlight(controller, overlay: { _ in EmptyView() }, tip: { _ in
            Text("Custom tip").onAppear { tipVisible.fulfill() }
        })

        let opened = expectation(description: "Late installation found the native view")
        let finished = expectation(description: "UIKit host finished presentation")
        controller.start(SpotlightSequence(id: "native.host") {
            SpotlightStep(target: Target.native)
        }, onEvent: { event in
            if case .opened = event { opened.fulfill() }
        }, onFinish: { reason in
            XCTAssertEqual(reason, .completed)
            finished.fulfill()
        })
        await fulfillment(of: [opened, tipVisible], timeout: 8)
        XCTAssertEqual(controller.resolvedTarget?.frame, target.convert(target.bounds, to: window))
        controller.advance()
        await fulfillment(of: [finished], timeout: 8)
        XCTAssertNil(root.presentedViewController)
    }

    func testNativeTargetResolvesNearestHostAndHonorsExplicitController() async throws {
        let outer = SpotlightController(store: .ephemeral)
        let inner = SpotlightController(store: .ephemeral)
        let replacement = SpotlightController(store: .ephemeral)
        let root = UIViewController()
        let child = UIViewController()
        let window = makeWindow()
        root.spotlight(outer)
        root.addChild(child)
        root.view.addSubview(child.view)
        child.didMove(toParent: root)
        window.rootViewController = root
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil }

        let view = UIView().spotlightTarget(Target.native)
        child.view.addSubview(view)
        let probe = try XCTUnwrap(view.subviews.compactMap { $0 as? SpotlightTargetProbe }.first)
        await probe.pendingUpdate?.value
        XCTAssertEqual(outer.bridgedTargets(for: Target.native, in: window).count, 1)

        child.spotlight(inner)
        child.spotlight(inner)
        await probe.pendingUpdate?.value
        XCTAssertEqual(child.children.count, 1)
        XCTAssertTrue(outer.bridgedTargets(for: Target.native, in: window).isEmpty)
        XCTAssertEqual(inner.bridgedTargets(for: Target.native, in: window).count, 1)

        child.spotlight(replacement)
        await probe.pendingUpdate?.value
        XCTAssertTrue(inner.bridgedTargets(for: Target.native, in: window).isEmpty)
        XCTAssertEqual(replacement.bridgedTargets(for: Target.native, in: window).count, 1)
        XCTAssertEqual(replacement.bridgedTargets(for: Target.native, in: window).count, 1)

        view.spotlightTarget(Target.native, in: inner)
        await probe.pendingUpdate?.value
        XCTAssertEqual(inner.bridgedTargets(for: Target.native, in: window).count, 1)
        XCTAssertTrue(replacement.bridgedTargets(for: Target.native, in: window).isEmpty)
    }

    func testReconfiguringNativeViewReplacesItsRegistration() async throws {
        let first = SpotlightController(store: .ephemeral)
        let second = SpotlightController(store: .ephemeral)
        let window = makeWindow()
        let view = UIView(frame: CGRect(x: 20, y: 30, width: 60, height: 40))
        window.addSubview(view)
        view.spotlightTarget(Target.first, in: first)
        let probe = try XCTUnwrap(view.subviews.compactMap { $0 as? SpotlightTargetProbe }.first)
        await probe.pendingUpdate?.value
        XCTAssertEqual(first.bridgedTargets(for: Target.first, in: window).count, 1)
        XCTAssertTrue(first.bridgedTargets(for: Target.first, in: makeWindow()).isEmpty)

        view.spotlightTarget(Target.second, in: second)
        view.spotlightTarget(Target.second, in: second, shape: .capsule, highlightPadding: 5)
        await probe.pendingUpdate?.value
        XCTAssertTrue(first.bridgedTargets(for: Target.first, in: window).isEmpty)
        let targets = second.bridgedTargets(for: Target.second, in: window)
        XCTAssertEqual(targets.count, 1)
        XCTAssertEqual(targets.first?.highlightPadding, 5)
        XCTAssertEqual(targets.first?.shape, .capsule)

        view.frame.size.width += 30
        view.layoutIfNeeded()
        await probe.pendingUpdate?.value
        XCTAssertEqual(second.bridgedTargets(for: Target.second, in: window).first?.frame, view.frame)

        view.removeFromSuperview()
        await probe.pendingUpdate?.value
        XCTAssertTrue(second.bridgedTargets(for: Target.second, in: window).isEmpty)
    }

    func testExternalTargetRegistrationRefreshesAnAlreadyWaitingHost() async throws {
        let revealed = expectation(description: "External view revealed")
        let controller = SpotlightController(store: .ephemeral)
        let window = makeWindow()
        let native = UIView(frame: CGRect(x: 30, y: 140, width: 120, height: 40))
        let host = UIHostingController(rootView: Color.white.spotlight(controller))
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.addSubview(native)
        defer { controller.cancel(); native.removeFromSuperview(); window.isHidden = true; window.rootViewController = nil }
        controller.start(SpotlightSequence(id: "external") {
            SpotlightStep(target: Target.native)
        }, onEvent: { event in
            if case .opened = event { revealed.fulfill() }
        })
        XCTAssertFalse(controller.isPresented)
        controller.setExternalTarget(Target.native, highlightPadding: 0) { suppliedWindow in
            XCTAssertTrue(suppliedWindow === window)
            return SpotlightUIKit.frame(of: native, in: suppliedWindow)
        }
        await fulfillment(of: [revealed], timeout: 8)
        XCTAssertEqual(controller.resolvedTarget?.frame, native.frame)
    }

    func testTabTargetRequiresOneVisibleButtonInItsWindow() throws {
        let window = makeWindow()
        window.isHidden = false
        defer { window.isHidden = true }

        let bar = UITabBar(frame: CGRect(x: 10, y: 80, width: 280, height: 50))
        window.addSubview(bar)
        func addButton(x: CGFloat) -> UIControl {
            let button = UIControl(frame: CGRect(x: x, y: 0, width: 100, height: 48))
            let label = UILabel(frame: button.bounds.insetBy(dx: 10, dy: 8))
            label.text = "Lessons"
            button.addSubview(label)
            bar.addSubview(button)
            return button
        }

        let lessons = addButton(x: 20)
        let controller = SpotlightController(store: .ephemeral)
        let target = try XCTUnwrap(controller.externalTarget(for: SpotlightTabItem(id: "lessons", titled: "Lessons")))
        XCTAssertEqual(target.frameProvider(window), lessons.convert(lessons.bounds, to: window))
        _ = addButton(x: 20) // Overlaid presentations of the same native tab.
        XCTAssertEqual(target.frameProvider(window), lessons.convert(lessons.bounds, to: window))
        let duplicate = addButton(x: 140)
        XCTAssertNil(target.frameProvider(window))
        duplicate.isHidden = true
        XCTAssertEqual(target.frameProvider(window), lessons.convert(lessons.bounds, to: window))
        bar.isHidden = true
        XCTAssertNil(target.frameProvider(window))
        XCTAssertNil(target.frameProvider(makeWindow()))
    }

    func testTargetFrameCannotLeakAcrossWindows() {
        let first = makeWindow()
        let second = makeWindow()
        first.isHidden = false
        defer { first.isHidden = true }
        let parent = UIView(frame: first.bounds)
        let view = UIView(frame: CGRect(x: 15, y: 25, width: 50, height: 60))
        first.addSubview(parent)
        parent.addSubview(view)
        XCTAssertEqual(SpotlightUIKit.frame(of: view, in: first), view.frame)
        XCTAssertNil(SpotlightUIKit.frame(of: view, in: second))
        view.isHidden = true
        XCTAssertNil(SpotlightUIKit.frame(of: view, in: first))
        view.isHidden = false
        parent.isHidden = true
        XCTAssertNil(SpotlightUIKit.frame(of: view, in: first))
        parent.isHidden = false
        parent.alpha = 0
        XCTAssertNil(SpotlightUIKit.frame(of: view, in: first))
    }

    func testLargeTextRendererProducesInspectableAttachment() async throws {
        let revealed = expectation(description: "Large text visible")
        let environmentRead = expectation(description: "Tip receives host text size")
        let controller = SpotlightController(store: .ephemeral)
        let window = makeWindow()
        let host = UIHostingController(rootView:
            VStack {
                Spacer()
                Text("Target").padding(20).background(.blue).spotlightTarget(Target.first)
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.white)
            .spotlight(controller) { context in
                DefaultSpotlightTip(context)
                    .background(TextSizeProbe { size in
                        XCTAssertEqual(size, .accessibility3)
                        environmentRead.fulfill()
                    })
            }
            .environment(\.dynamicTypeSize, .accessibility3)
        )
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { controller.cancel(); window.isHidden = true; window.rootViewController = nil }
        controller.start(SpotlightSequence(id: "large-text") {
            SpotlightStep(target: Target.first, message: String(repeating: "A long localized explanation. ", count: 20))
        }, onEvent: { event in
            if case .opened = event { revealed.fulfill() }
        })
        await fulfillment(of: [revealed, environmentRead], timeout: 8)
        if let transition = host.presentedViewController?.transitionCoordinator {
            await withCheckedContinuation { continuation in
                transition.animate(alongsideTransition: nil) { _ in continuation.resume() }
            }
        }
        window.layoutIfNeeded()
        let image = UIGraphicsImageRenderer(bounds: window.bounds).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let attachment = XCTAttachment(image: image)
        attachment.name = "Spotlight-large-dynamic-type"
        attachment.lifetime = .keepAlways
        add(attachment)
        XCTAssertNotNil(host.presentedViewController)
    }

    private func makeWindow() -> UIWindow {
        if let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first {
            return UIWindow(windowScene: scene)
        }
        return UIWindow(frame: CGRect(x: 0, y: 0, width: 393, height: 852))
    }
}

private final class AppearanceObserver: UIViewController {
    var onAppear: (() -> Void)?

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        onAppear?()
    }
}

private struct TextSizeProbe: View {
    @Environment(\.dynamicTypeSize) private var size
    let onRead: (DynamicTypeSize) -> Void

    var body: some View {
        Color.clear.onAppear { onRead(size) }
    }
}

@MainActor
private struct WrapperLifecycleView: View {
    @Spotlight(store: .ephemeral) private var spotlight
    let render: Int
    let onRead: (Int, SpotlightController) -> Void
    let onIndexChange: (Int) -> Void

    var body: some View {
        Text("Step \(spotlight.currentIndex)")
            .onSpotlightValueChange(of: render, initial: true) { render in onRead(render, spotlight) }
            .onSpotlightValueChange(of: spotlight.currentIndex) { index in onIndexChange(index) }
    }
}

private struct IndependentTargetHost: UIViewControllerRepresentable {
    let controller: SpotlightController
    let prepare: () -> Void

    func makeUIViewController(context: Context) -> UIHostingController<AnyView> {
        UIHostingController(rootView: AnyView(
            Text("Isolated cell")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.blue)
                .spotlightTarget(Target.island, in: controller, prepare: prepare)
        ))
    }

    func updateUIViewController(_ controller: UIHostingController<AnyView>, context: Context) {}
}
