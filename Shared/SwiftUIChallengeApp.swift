import SwiftUI

@main
struct SwiftUIChallengeApp: App {
    let model = Model()
    var body: some Scene {
        WindowGroup {
            ContentView(model: model)
        }
    }
}
