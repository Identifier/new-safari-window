//
//  New_Safari_WindowApp.swift
//  New Safari Window
//
//  Originally created by Daisuke Sakurai on 2024/05/03.
//  Modified by Identifier on 2026/12/01.
//
//  When launched (by itself, or as the default browser with one or more URLs),
//  it opens each request in a new Safari window and then quits.

import SwiftUI

// App sandboxing has to be disabled to access Safari.
// Apple events have to be enabled to use AppleScript.

// Custom app delegate. Will be called at start up.
class AppDelegate: NSObject, NSApplicationDelegate {
    private var openedURLs = false

    // Called only when macOS asks us to open URLs (e.g. we're the default browser).
    // At launch, this arrives before applicationDidFinishLaunching.
    func application(_ application: NSApplication, open urls: [URL]) {

        Task.init {
            // Register this app as the default browser.
            try? await NSWorkspace.shared.setDefaultApplication(
                                                 at: Bundle.main.bundleURL,
                                                 toOpenURLsWithScheme: "http")
        }

        openedURLs = true
        urls.forEach {
            openSafariWindow($0)
        }
    }

    // Accept the URL as an input argument
    // Security warning: don't concatenate a URL into this string. It will be prone to code injection attacks.
    func openSafariWindow(_ url: URL? = nil) {
        let appleScriptString = """
        on run argv
            tell application "Safari"
                if (count of argv) is 0 then
                    make new document
                else
                    make new document with properties {URL: item 1 of argv}
                end if
                activate
            end tell
        end run
        """
        // `activate` brings all Safari windows to the top.
        // This brings the window to the top within all windows of Safari, but will not bring it further afront above other apps.
        // tell application "System Events" to perform action "AXRaise" of newWindow
        
        // This is the only solid way in Swift to use AppleScript with parameters.
        Process.launchedProcess(launchPath: "/usr/bin/osascript", arguments: ["-e", appleScriptString] + (url.map { [$0.absoluteString] } ?? []))
    }

    // Initialization of the app ended. We quit the app.
    func applicationDidFinishLaunching(_ notification: Notification) {
        if !openedURLs {
            // Launched with no URL (Dock, Spotlight, Xcode's Run button): just open an empty Safari window.
            openSafariWindow()
        }

        // Quit the app.
        NSApplication.shared.terminate(self)
    }
}

@main
struct New_Safari_WindowApp: App {
    
    // Set the custom application delegate
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
