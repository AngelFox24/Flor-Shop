import SwiftUI
import OSLog

/// A way to specify navigation
@Observable
final class FlorShopRouter {
    let id = UUID()
    let level: Int

    /// Specifies which tab the router was build for
    let identifierTab: TabDestination?

    /// Only relevant for the `level 0` root router. Defines the tab to select
    var selectedTab: TabDestination = .pointOfSale

    /// Values presented in the navigation stack
    var navigationStackPath: [PushDestination] = []

    /// Current presented sheet
    var presentingSheet: SheetDestination?

    /// Current presented full screen
    var presentingFullScreen: FullScreenDestination?

    let logger = Logger(subsystem: AppConfig.bundleID, category: "Navigation")

    /// Reference to the parent router to form a hierarchy
    /// Router levels increase for the children
    weak var parent: FlorShopRouter?

    /// A way to track which router is visible/active
    /// Used for deep link resolution
    private(set) var isActive: Bool = false

    init(level: Int, identifierTab: TabDestination?) {
        self.level = level
        self.identifierTab = identifierTab
        self.parent = nil

//        logger.debug("\(self.debugDescription) initialized")
    }

    deinit {
//        logger.debug("\(self.debugDescription) cleared")
    }

    private func resetContent() {
        navigationStackPath = []
        presentingSheet = nil
        presentingFullScreen = nil
    }
}

// MARK: - Router Management

extension FlorShopRouter {
    func childRouter(for tab: TabDestination? = nil) -> FlorShopRouter {
        let router = FlorShopRouter(level: level + 1, identifierTab: tab ?? identifierTab)
        router.parent = self
        return router
    }

    func setActive() {
//        logger.debug("\(self.debugDescription): \(#function)")
        parent?.resignActive()
        isActive = true
    }

    func resignActive() {
//        logger.debug("\(self.debugDescription): \(#function)")
        isActive = false
        parent?.setActive()
    }

    static func previewRouter() -> FlorShopRouter {
        FlorShopRouter(level: 0, identifierTab: nil)
    }
}

// MARK: - Navigation

extension FlorShopRouter {
    func back() {
//        logger.debug("\(self.debugDescription): \(#function)")
        guard !navigationStackPath.isEmpty else { return }
        navigationStackPath.removeLast()
    }
    
    func navigate(to destination: Destination) {
        switch destination {
        case let .tab(tab):
            select(tab: tab)

        case let .push(destination):
            push(destination)

        case let .sheet(destination):
            present(sheet: destination)

        case let .fullScreen(destination):
            present(fullScreen: destination)
        }
    }

    func select(tab destination: TabDestination) {
        logger.debug("\(self.debugDescription) \(#function) \(destination.rawValue)")
        if level == 0 {
            selectedTab = destination
        } else {
            parent?.select(tab: destination)
            resetContent()
        }
    }

    func push(_ destination: PushDestination) {
        logger.debug("\(self.debugDescription): \(#function) \(destination)")
        navigationStackPath.append(destination)
    }
    //TODO: Add sheet destionations
    func present(sheet destination: SheetDestination) {
//        logger.debug("\(self.debugDescription): \(#function) \(destination)")
        presentingSheet = destination
    }
    //TODO: Add fullScreen destionations
    func present(fullScreen destination: FullScreenDestination) {
//        logger.debug("\(self.debugDescription): \(#function) \(destination)")
//        presentingFullScreen = destination
    }

    func deepLinkOpen(to destination: Destination) {
        guard isActive else { return }

//        logger.debug("\(self.debugDescription): \(#function) \(destination)")
        navigate(to: destination)
    }
}

extension FlorShopRouter: CustomDebugStringConvertible {
    var debugDescription: String {
        "Router[\(shortId) - \(identifierTabName) - Level: \(level)]"
    }

    private var shortId: String { String(id.uuidString.split(separator: "-").first ?? "") }

    private var identifierTabName: String {
        identifierTab?.rawValue ?? "No Tab"
    }
}

extension FlorShopRouter {
    func dismissSheet() {
        presentingSheet = nil
    }
    func dismissFullscreen() {
        presentingFullScreen = nil
    }
}

