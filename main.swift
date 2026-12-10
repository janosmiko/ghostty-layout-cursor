import Carbon
import Cocoa

// Ghostty config lines for each layout. Layouts that are not in this map keep the theme cursor.
// Shader paths are relative to ~/.config/ghostty, where `make install` copies flags/.
let settings = [
    "com.apple.keylayout.Hungarian-QWERTY": "custom-shader = shaders/ghostty-layout-cursor/hu.glsl\n",
]

let includeFile = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent(".config/ghostty/layout-cursor")

func currentLayoutID() -> String? {
    let source = TISCopyCurrentKeyboardLayoutInputSource().takeRetainedValue()
    guard let id = TISGetInputSourceProperty(source, kTISPropertyInputSourceID) else { return nil }
    return Unmanaged<CFString>.fromOpaque(id).takeUnretainedValue() as String
}

func apply() {
    let line = currentLayoutID().flatMap { settings[$0] } ?? ""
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
