import SwiftUI

extension View {
    @ViewBuilder
    func onSpotlightValueChange<Value: Equatable>(
        of value: Value,
        initial: Bool = false,
        perform: @escaping (Value) -> Void
    ) -> some View {
        if #available(iOS 17, *) {
            onChange(of: value, initial: initial) { _, value in perform(value) }
        } else {
            onAppear { if initial { perform(value) } }
                .onChange(of: value, perform: perform)
        }
    }

    @ViewBuilder
    func spotlightScrollBounce() -> some View {
        if #available(iOS 16.4, *) {
            scrollBounceBehavior(.basedOnSize)
        } else {
            self
        }
    }
}
