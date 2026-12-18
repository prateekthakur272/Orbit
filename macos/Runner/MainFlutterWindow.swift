import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  /// Keep the window eligible for macOS's green-button menu (Full Screen, Move & Resize, Fill & Arrange).
  /// The window plugin can reset the collection behaviour, so enforce it here rather than setting it once.
  override var collectionBehavior: NSWindow.CollectionBehavior {
    get { super.collectionBehavior }
    set {
      var behavior = newValue
      behavior.remove([.fullScreenNone, .fullScreenAuxiliary, .fullScreenDisallowsTiling])
      behavior.insert(.fullScreenPrimary)
      super.collectionBehavior = behavior
    }
  }

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    // Remember the window's size and position across launches, the same way the SwiftUI
    // app's WindowGroup does: AppKit saves the frame under this name and restores it.
    let autosaveName = "OrbitMainWindow"
    if !self.setFrameUsingName(autosaveName) {
      self.setContentSize(NSSize(width: 1280, height: 820))
      self.center()
    }
    self.setFrameAutosaveName(autosaveName)

    // Resizable, zoomable and tileable, like a standard document window.
    self.styleMask.insert([.resizable, .miniaturizable, .closable])
    self.collectionBehavior = self.collectionBehavior  // applies the enforced behaviour above
    self.standardWindowButton(.zoomButton)?.isEnabled = true

    // Avoid the black flash on launch: keep the window invisible until Dart
    // has rendered its first frame (main.dart then calls setOpacity(1) and
    // show()), and match the app background in case it is revealed earlier.
    let isDark = NSApp.effectiveAppearance
      .bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
    self.backgroundColor = isDark
      ? NSColor(srgbRed: 0x11 / 255.0, green: 0x15 / 255.0, blue: 0x1C / 255.0, alpha: 1)
      : NSColor(srgbRed: 0xF1 / 255.0, green: 0xF4 / 255.0, blue: 0xF9 / 255.0, alpha: 1)
    self.alphaValue = 0

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
