import Foundation

/// Process-wide shared stores.
///
/// The phone UI (`AudiobookApp`) and the CarPlay scene (`CarPlaySceneDelegate`)
/// run in the same process but are separate scenes, so they read the same
/// instances from here. That keeps playback, progress and data in sync between
/// the phone and the car.
enum AppServices {
    static let repository = MockRepository()
    static let player = PlayerStore()
}
