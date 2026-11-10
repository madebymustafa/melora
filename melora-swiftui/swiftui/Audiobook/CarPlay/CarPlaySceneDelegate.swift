import CarPlay
import UIKit

/// Entry point of the CarPlay audio app.
///
/// Registered in `Config/Info.plist` under `UIApplicationSceneManifest` with the
/// `CPTemplateApplicationSceneSessionRoleApplication` role. It uses the same
/// `PlayerStore` and `MockRepository` as the phone UI (see `AppServices`), so
/// starting a book in the car updates the phone's mini player and vice versa.
///
/// Layout:
/// - Tab bar: Home (keep listening + featured shelves), Library, Browse (categories).
/// - Selecting a book plays it and pushes the shared Now Playing screen, which
///   has a Chapters button and a playback-rate button.
final class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
    private var interfaceController: CPInterfaceController?
    private var templates: CarPlayTemplates?

    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didConnect interfaceController: CPInterfaceController
    ) {
        self.interfaceController = interfaceController
        let templates = CarPlayTemplates(
            interfaceController: interfaceController,
            repository: AppServices.repository,
            player: AppServices.player
        )
        self.templates = templates
        interfaceController.setRootTemplate(templates.makeRoot(), animated: false, completion: nil)
    }

    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didDisconnectInterfaceController interfaceController: CPInterfaceController
    ) {
        templates?.stopObserving()
        templates = nil
        self.interfaceController = nil
    }
}
