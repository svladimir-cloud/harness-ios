import SwiftUI

@main
struct DelaApp: App {
    var body: some Scene {
        WindowGroup {
            NowView(data: Demo.now())
        }
    }
}
