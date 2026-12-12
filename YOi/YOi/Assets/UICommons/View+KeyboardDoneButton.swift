import SwiftUI

extension View {
    func keyboardDoneButton(action: @escaping () -> Void) -> some View {
        NavigationStack {
            toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()

                    Button("common.action.done", action: action)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .containerBackground(.clear, for: .navigation)
        }
    }
}
