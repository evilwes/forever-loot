import AppKit
import WebKit

// Forever Loot — Mac-app (wrapper) rond het HTML5-spel.
// Het spelbestand forever-loot.html zit in de app-bundle (Resources)
// en wordt via een eigen URL-schema (foreverloot://) geserveerd.
// Zo heeft het spel een vaste origin en blijft localStorage
// (highscores, instellingen) bewaard in de standaard
// website-data-store — betrouwbaarder dan file://, waar de
// origin ondoorzichtig is en opslag kan verdwijnen.

final class GameSchemeHandler: NSObject, WKURLSchemeHandler {
    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
        guard let url = urlSchemeTask.request.url,
              url.host == "game",
              url.path == "/forever-loot.html",
              let fileURL = Bundle.main.url(forResource: "forever-loot",
                                            withExtension: "html"),
              let data = try? Data(contentsOf: fileURL) else {
            urlSchemeTask.didFailWithError(
                NSError(domain: "ForeverLoot", code: 404,
                        userInfo: [NSLocalizedDescriptionKey:
                                   "Spelbestand niet gevonden in de app."]))
            return
        }
        let response = URLResponse(url: url,
                                   mimeType: "text/html",
                                   expectedContentLength: data.count,
                                   textEncodingName: "utf-8")
        urlSchemeTask.didReceive(response)
        urlSchemeTask.didReceive(data)
        urlSchemeTask.didFinish()
    }

    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {}
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    var webView: WKWebView!
    let schemeHandler = GameSchemeHandler()

    func applicationDidFinishLaunching(_ notification: Notification) {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default() // highscores blijven bewaard
        config.setURLSchemeHandler(schemeHandler, forURLScheme: "foreverloot")
        // Geluid mag direct spelen; het spel start audio pas na
        // de eerste toets/klik, zoals in de browser.
        config.mediaTypesRequiringUserActionForPlayback = []

        webView = WKWebView(frame: .zero, configuration: config)
        // Geen nagemaakte user-agent (les van Slaaf.app).

        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1280, height: 720),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered, defer: false)
        window.title = "Forever Loot"
        window.contentView = webView
        window.contentMinSize = NSSize(width: 800, height: 450)
        window.center()
        window.setFrameAutosaveName("ForeverLootMainWindow")
        window.makeKeyAndOrderFront(nil)
        window.makeFirstResponder(webView)

        buildMenu()
        loadGame()
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }

    func loadGame() {
        if let url = URL(string: "foreverloot://game/forever-loot.html") {
            webView.load(URLRequest(url: url))
        }
    }

    @objc func reloadGame() { loadGame() }
    @objc func toggleFullscreen() { window.toggleFullScreen(nil) }
    @objc func closeWindow() { window.performClose(nil) }

    func buildMenu() {
        let mainMenu = NSMenu()

        let appItem = NSMenuItem()
        mainMenu.addItem(appItem)
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "Over Forever Loot",
                        action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)),
                        keyEquivalent: "")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "Stop Forever Loot",
                        action: #selector(NSApplication.terminate(_:)),
                        keyEquivalent: "q")
        appItem.submenu = appMenu

        let viewItem = NSMenuItem()
        mainMenu.addItem(viewItem)
        let viewMenu = NSMenu(title: "Weergave")
        let fullscreenItem = viewMenu.addItem(
            withTitle: "Volledig scherm",
            action: #selector(toggleFullscreen), keyEquivalent: "f")
        fullscreenItem.keyEquivalentModifierMask = [.command, .control]
        viewMenu.addItem(withTitle: "Herlaad spel",
                         action: #selector(reloadGame), keyEquivalent: "r")
        viewMenu.addItem(.separator())
        viewMenu.addItem(withTitle: "Sluit venster",
                         action: #selector(closeWindow), keyEquivalent: "w")
        viewItem.submenu = viewMenu

        NSApp.mainMenu = mainMenu
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
