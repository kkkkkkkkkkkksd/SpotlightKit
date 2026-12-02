import SwiftUI

let exampleAccent = Color(red: 0.48, green: 0.36, blue: 1)
let exampleBackground = UIColor { traits in
    traits.userInterfaceStyle == .dark ? .black : UIColor(white: 0.89, alpha: 1)
}
