import SwiftUI

struct SpotlightAnchor {
    let anchor: Anchor<CGRect>
    let shape: SpotlightHighlightShape?
    let highlightPadding: SpotlightHighlightPadding?
    /// Optional bridge for a custom scroll container, invoked once per step.
    let prepare: (() -> Void)?
    var scrollTarget: SpotlightScrollTarget? = nil
}

struct SpotlightPreferenceKey: PreferenceKey {
    static var defaultValue: [AnyHashable: [SpotlightAnchor]] { [:] }
    static func reduce(value: inout [AnyHashable: [SpotlightAnchor]], nextValue: () -> [AnyHashable: [SpotlightAnchor]]) {
        value.merge(nextValue()) { $0 + $1 }
    }
}
