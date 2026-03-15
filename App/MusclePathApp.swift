import SwiftUI
import FirebaseCore

@main
struct MusclePathApp: App {
    init() {
         FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            LoginView()
        }
    }
}
