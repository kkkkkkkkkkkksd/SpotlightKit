import Foundation

/// Durations are seconds per phase. UIKit controls the full-screen cross dissolve.
public struct SpotlightMotion: Equatable, Sendable {
    public typealias Curve = SpotlightAnimationCurve

    private var storedTipDuration: TimeInterval = 0
    public var tipDuration: TimeInterval {
        get { storedTipDuration }
        set { storedTipDuration = newValue.validPhaseDuration }
    }

    private var storedCutoutDuration: TimeInterval = 0
    public var cutoutDuration: TimeInterval {
        get { storedCutoutDuration }
        set { storedCutoutDuration = newValue.validPhaseDuration }
    }

    private var storedScrollDuration: TimeInterval = 0
    public var scrollDuration: TimeInterval {
        get { storedScrollDuration }
        set { storedScrollDuration = newValue.validPhaseDuration }
    }

    public var curve: SpotlightAnimationCurve

    /// A phase inherits the shared duration unless it supplies its own.
    /// Zero, negative and non-finite durations disable the phase's animation.
    public init(
        duration: TimeInterval = 0.25,
        tipDuration: TimeInterval? = nil,
        cutoutDuration: TimeInterval? = nil,
        scrollDuration: TimeInterval? = nil,
        curve: SpotlightAnimationCurve = .easeInOut
    ) {
        self.curve = curve
        self.tipDuration = tipDuration ?? duration
        self.cutoutDuration = cutoutDuration ?? duration
        self.scrollDuration = scrollDuration ?? duration
    }

    public static var none: Self { .init(duration: 0) }

    var isAnimated: Bool { tipDuration > 0 || cutoutDuration > 0 || scrollDuration > 0 }

    func respectingReduceMotion(_ reduceMotion: Bool) -> Self {
        reduceMotion ? .none : self
    }
}

private extension TimeInterval {
    var validPhaseDuration: TimeInterval {
        isFinite ? max(0, self) : 0
    }
}
