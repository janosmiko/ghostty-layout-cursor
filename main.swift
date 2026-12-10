import Carbon
import Cocoa

// Layouts that are not in this map keep the cursor color of the Ghostty theme.
let colors = ["com.apple.keylayout.Hungarian-QWERTY": "#f7768e"]

let includeFile = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent(".config/ghostty/layout-cursor")

func currentLayoutID() -> String? {
    let source = TISCopyCurrentKeyboardLayoutInputSource().takeRetainedValue()
    guard let id = TISGetInputSourceProperty(source, kTISPropertyInputSourceID) else { return nil }
    return Unmanaged<CFString>.fromOpaque(id).takeUnretainedValue() as String
}

func apply() {
    let line = currentLayoutID().flatMap { colors[$0] }.map { "cursor-color = \($0)\n" } ?? ""
    // Each reload costs Ghostty a config parse and a shader rebuild, so skip it when nothing changed.
    if (try? String(contentsOf: includeFile, encoding: .utf8)) == line { return }
    do {
        try line.write(to: includeFile, atomically: true, encoding: .utf8)
    } catch {
        FileHandle.standardError.write(Data("write \(includeFile.path): \(error)\n".utf8))
        return
    }
    for app in NSRunningApplication.runningApplications(withBundleIdentifier: "com.mitchellh.ghostty") {
        kill(app.processIdentifier, SIGUSR2)
    }
}

DistributedNotificationCenter.default().addObserver(
    forName: NSNotification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String),
    object: nil, queue: .main
) { _ in apply() }

apply()
RunLoop.main.run()
