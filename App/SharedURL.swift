import AppIntents
import Foundation

struct OpenInSalonCast: AppIntent {
    static var title: LocalizedStringResource = "Ouvrir dans SalonCast"
    static var openAppWhenRun: Bool = true

    @Parameter(title: "Adresse")
    var address: URL

    @MainActor
    func perform() async throws -> some IntentResult {
        UserDefaults.standard.set(address.absoluteString, forKey: "incomingURL")
        NotificationCenter.default.post(name: Notification.Name("SalonCastSharedURL"), object: nil)
        return .result()
    }
}
