import Foundation
import OSLog
import SwiftUI
import UserNotifications

/// A logger for the MVVMRSkipDemo module.
let logger: Logger = Logger(subsystem: "com.joe.mvvmrskip.demo", category: "MVVMRSkipDemo")

/// The shared top-level view for the app, loaded from the platform-specific App delegates.
///
/// This is the Skip entry point that folds in MVVMR's app setup that previously lived in the
/// `@main MVVMRDemoApp` Scene: it owns the single `AppRouter`, injects it into the View tree via
/// `.environment`, and hands it to the non-View `NotificationCoordinator` in `.task`. The MVVMR
/// ownership model (router owned at the top, injected via `@Environment`) is unchanged — it is just
/// hosted in a `View` here instead of an `App`, because Skip owns the `@main`/Scene/Activity.
public struct MVVMRSkipDemoRootView : View {
    @State private var router = AppRouter()
    @State private var notifications = NotificationCoordinator()

    public init() {
    }

    public var body: some View {
        RootView()
            .environment(router)                     // inject into the View tree
            .task {
                notifications.router = router         // non-View consumer gets it manually
                UNUserNotificationCenter.current().delegate = notifications
            }
    }
}

/// Global application delegate functions.
///
/// These functions can update a shared observable object to communicate app state changes to interested views.
public final class MVVMRSkipDemoAppDelegate : Sendable {
    public static let shared = MVVMRSkipDemoAppDelegate()

    private init() {
    }

    public func onInit() {
        logger.debug("onInit")
    }

    public func onLaunch() {
        logger.debug("onLaunch")
    }

    public func onResume() {
        logger.debug("onResume")
    }

    public func onPause() {
        logger.debug("onPause")
    }

    public func onStop() {
        logger.debug("onStop")
    }

    public func onDestroy() {
        logger.debug("onDestroy")
    }

    public func onLowMemory() {
        logger.debug("onLowMemory")
    }
}
