import SwiftUI

/// Pure geometry used by the renderer and covered by boundary tests.
enum SpotlightLayout {
    static func target(rect: CGRect, shape: SpotlightHighlightShape, highlightPadding: CGFloat) -> SpotlightResolvedTarget? {
        guard rect.width > 0, rect.height > 0,
              [rect.minX, rect.minY, rect.width, rect.height, highlightPadding].allSatisfy(\.isFinite) else { return nil }
        let padded = rect.insetBy(dx: -highlightPadding, dy: -highlightPadding)
        guard padded.width > 0, padded.height > 0 else { return nil }
        switch shape {
        case .circle:
            let circle = padded.boundingCircle()
            return SpotlightResolvedTarget(frame: circle, cornerRadius: circle.height / 2)
        case .capsule:
            return SpotlightResolvedTarget(frame: padded, cornerRadius: min(padded.width, padded.height) / 2)
        case .roundedRectangle(let radius):
            return SpotlightResolvedTarget(frame: padded, cornerRadius: max(0, radius))
        }
    }

    static func tip(cutout: CGRect, safeRect: CGRect, height: CGFloat, style: SpotlightStyleToken) -> CGRect {
        let available = safeRect.inset(by: style.tipInsets)
        let width = max(0, available.width - max(0, style.tipHorizontalMargin) * 2)
        let spacing = max(0, style.tipSpacing)
        let above = max(0, min(available.height, cutout.minY - spacing - available.minY))
        let below = max(0, min(available.height, available.maxY - cutout.maxY - spacing))
        let naturalHeight = max(1, height)
        let useBelow: Bool
        switch style.tipPlacement {
        case .above: useBelow = false
        case .below: useBelow = true
        case .automatic:
            // Prefer below when it fits, otherwise use the side with more room.
            useBelow = naturalHeight <= below || below >= above
        }
        let space = useBelow ? below : above
        // If neither side is usable, keep an independently scrollable tip inside the safe area.
        let fallback = space < min(80, naturalHeight)
        let fittedHeight = min(naturalHeight, max(0, fallback ? available.height : space))
        let desiredY: CGFloat
        if fallback {
            desiredY = available.midY - fittedHeight / 2
        } else if useBelow {
            desiredY = cutout.maxY + spacing
        } else {
            desiredY = cutout.minY - spacing - fittedHeight
        }
        let y = max(available.minY, min(desiredY, available.maxY - fittedHeight))
        return CGRect(x: available.midX - width / 2, y: y, width: width, height: fittedHeight)
    }
}
