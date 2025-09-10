import Flutter
import UIKit
import Stripe

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    
    // Stripe configuration will be set from Flutter side
    // STPAPIClient.shared.publishableKey = "pk_test_..."
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
