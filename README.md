# Localization_Swift

A Swift Package with runtime localization utilities plus UIKit, AppKit and SwiftUI helpers for iOS and macOS.

- **Platforms:** iOS 15+, macOS 12+
- **Swift tools version:** 6.0

## Contents

- [What's inside](#whats-inside)
- [Installation](#installation)
- [Localization](#localization)
- [Toast (SwiftUI)](#toast-swiftui)
- [Loader](#loader)
- [Progress HUD](#progress-hud)
- [Before/After slider](#beforeafter-slider)
- [Shimmer and breathing effects](#shimmer-and-breathing-effects)
- [Gradient background](#gradient-background)
- [Other SwiftUI modifiers](#other-swiftui-modifiers)
- [UIKit and AppKit view helpers](#uikit-and-appkit-view-helpers)
- [Colors](#colors)
- [Toasts for UIKit (iOS)](#toasts-for-uikit-ios)
- [Floating toast window (macOS)](#floating-toast-window-macos)
- [Growing text view](#growing-text-view)
- [Network monitoring](#network-monitoring)
- [Proxy monitoring](#proxy-monitoring)
- [Foundation, UIKit and AppKit extensions](#foundation-uikit-and-appkit-extensions)
- [macOS helper classes](#macos-helper-classes)
- [Platform type aliases](#platform-type-aliases)

## What's inside

| Area | Highlights | iOS | macOS |
|---|---|:-:|:-:|
| Localization | `Localized()`, `.localized()`, runtime language switching, SwiftUI live refresh | ✅ | ✅ |
| Toast (SwiftUI) | `.toast(...)` with image, subtitle, alignment, Liquid Glass | ✅ | ✅ |
| Loader | `.loader(isLoading:)` that blocks interaction | ✅ | ✅ |
| Progress HUD | `ProgressHudUtility`, `MBProgressHUD` | ✅ | ✅ |
| Before/After slider | `BeforeAfterSliderView` | ✅ | ✅ |
| Effects | `.shimmer`, `.breathing`, `.addShimmerAndBreathingEffect` | ✅ | ✅ |
| Gradient background | `GradientBackgroundView`, `embedGradientBackground` | ✅ | ✅ |
| View helpers | `dropShadow`, `slideOver`, `addHostedView` | ✅ | ✅ |
| Colors | Hex and 0–255 initializers | ✅ | ✅ |
| UIKit toasts | `Toast`, `ToastQueue` | ✅ | – |
| macOS floating toast | `ToastWindowController` | – | ✅ |
| Growing text view | `GrowingTextView` (iOS), `GrowingTextScrollView` (macOS) | ✅ | ✅ |
| Network monitoring | `NetworkManager` | ✅ | ✅ |
| Proxy monitoring | `ProxyMonitor` | ✅ | ✅ |
| macOS helpers | `DraggableImageView`, `NonClickableView`, `NoArrowKeysCollectionView` | – | ✅ |

## Installation

In Xcode choose **File ▸ Add Package Dependencies…** and paste:

```
https://github.com/Waleedsa465/LocalizationSPM.git
```

Select the **`main` branch** as the dependency rule. (The existing tags use a `v-1.0.x` format, which Swift Package Manager does not read as versions.)

Or in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/Waleedsa465/LocalizationSPM.git", branch: "main")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            .product(name: "Localization_Swift", package: "LocalizationSPM")
        ]
    )
]
```

Then:

```swift
import Localization_Swift
```

To get new changes in an existing project: **File ▸ Packages ▸ Update to Latest Package Versions**.

## Localization

### Language files

Add one `.lproj` folder per language to your app target (`en.lproj/Localizable.strings`, `fr.lproj/Localizable.strings`, …). If there is no folder for the current language, `Base.lproj` is used. If the key is not found, the key itself is returned.

### Reading strings

```swift
Localized("welcome_message")
Localized("greeting_format", arguments: "Sam")
LocalizedPlural("items_count", argument: 3)

"welcome_message".localized()
"greeting_format".localizedFormat("Sam")
"items_count".localizedPlural(3)
```

Custom table or bundle:

```swift
"welcome_message".localized(using: "CustomTable")
"welcome_message".localized(in: Bundle.main)
"welcome_message".localized(using: "CustomTable", in: Bundle.main)

"greeting_format".localizedFormat(arguments: "Sam", using: "CustomTable")
"items_count".localizedPlural(argument: 3, in: Bundle.main)

"welcome_message".hasLocalization()          // true if the key exists
```

### Switching language at runtime

```swift
Localize.availableLanguages()                // includes "Base" if present
Localize.availableLanguages(true)            // excludes "Base"
Localize.currentLanguage()                   // "en"
Localize.defaultLanguage()
Localize.setCurrentLanguage("fr")            // saved in UserDefaults
Localize.resetCurrentLanguageToDefault()
Localize.displayNameForLanguage("fr")        // name written in the current language
```

`setCurrentLanguage` falls back to the default language if your app does not contain the requested one.

Observe changes:

```swift
NotificationCenter.default.addObserver(
    forName: Notification.Name(LCLLanguageChangeNotification),
    object: nil,
    queue: .main
) { _ in
    // reload your UI
}
```

### SwiftUI

```swift
// Put this on your root view
ContentView()
    .observeLocalization()

// A Text that uses the current language
Text(localized: "welcome_message")
Text(localized: "welcome_message", tableName: "CustomTable")
```

`observeLocalization()` rebuilds the view when the language changes, so `@State` inside it resets. `LocalizationObserver.shared.language` is also available as a published value.

### Localizing a UIKit or AppKit view hierarchy

Set the **localization key as the text** of your control (in code or Interface Builder), then call:

```swift
LocalizationUtility.localizeViewHierarchy(view: view)   // show translations
LocalizationUtility.resetToLocalizationKeys(view: view) // show the keys again
```

The original key is remembered, so calling it again after a language change works.

| Platform | Controls handled |
|---|---|
| iOS | `UILabel`, `UIButton` (normal title), `UITextField` placeholder, `UISegmentedControl`, `UITabBar`; table and collection views are reloaded |
| macOS | `NSTextField` text and placeholder, `NSButton`, `NSSegmentedControl`; table and collection views are reloaded |

## Toast (SwiftUI)

A toast that animates in, dismisses itself, and can also be tapped to dismiss.

- **iOS:** appears inside the view you attach it to. Attach it to the screen's root view.
- **macOS:** aligns to the **whole app window**, even when attached to a sidebar or detail view.

```swift
struct ContentView: View {
    @State private var showToast = false

    var body: some View {
        Button("Save") { showToast = true }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .toast(isPresented: $showToast, title: "Saved")
    }
}
```

### Use cases

```swift
// 1. Title only
.toast(isPresented: $showToast, title: "Copied")

// 2. Title and subheading
.toast(isPresented: $showToast, title: "Saved", subtitle: "Your changes are safe.")

// 3. Image and title (title is vertically centered with the image)
.toast(isPresented: $showToast, icon: Image("photo"), title: "Uploaded")

// 4. Image, title and subheading
.toast(isPresented: $showToast, icon: Image("photo"), title: "Uploaded", subtitle: "1 photo")

// 5. SF Symbol (use .fit so it is not cropped)
.toast(isPresented: $showToast, icon: Image(systemName: "checkmark.circle.fill"),
       title: "Done", iconColor: .green, imageContentMode: .fit)

// 6. Top, with 40 pt from the top
.toast(isPresented: $showToast, title: "Top", alignment: .top, topPadding: 40)

// 7. Bottom, with 60 pt from the bottom
.toast(isPresented: $showToast, title: "Bottom", alignment: .bottom, bottomPadding: 60)

// 8. Corner
.toast(isPresented: $showToast, title: "Corner", alignment: .topTrailing,
       topPadding: 16, trailingPadding: 16)

// 9. Without glass: white card with a drop shadow
.toast(isPresented: $showToast, title: "Saved", isGlass: false)

// 10. Custom colors without glass
.toast(isPresented: $showToast, title: "Error", textColor: .white,
       backgroundColor: .red, isGlass: false)

// 11. Longer duration, with a callback
.toast(isPresented: $showToast, title: "Syncing", duration: 5,
       onDismiss: { print("dismissed") })

// 12. Stays until tapped
.toast(isPresented: $showToast, title: "Tap to close", duration: 0)
```

### Parameters

| Parameter | Default | Description |
|---|---|---|
| `isPresented` | required | Binding that shows the toast |
| `title` | required | Main text |
| `icon` | `nil` | Optional image |
| `subtitle` | `nil` | Optional subheading |
| `iconColor` | `nil` (title color) | Tint for SF Symbols and template images |
| `imageWidth` / `imageHeight` | `48` / `48` | Image frame (square by default) |
| `imageContentMode` | `.fill` | `.fill` crops, `.fit` shows the whole image |
| `textColor` | `nil` | `nil` = label color on glass, black on the card |
| `subtitleColor` | `nil` | `nil` = secondary color on glass, grey on the card |
| `backgroundColor` | `.white` | Card color; not used by glass |
| `maxWidth` | `320` | Maximum width |
| `cornerRadius` | `34` | Short toasts get fully rounded ends |
| `duration` | `2` | Seconds; `0` keeps it until tapped |
| `isGlass` | `true` | Clear Liquid Glass on iOS 26 / macOS 26 or newer; the card on older systems |
| `alignment` | `.center` | Any SwiftUI `Alignment` |
| `topPadding`, `bottomPadding`, `leadingPadding`, `trailingPadding` | `20` | Space from each side |
| `onDismiss` | `nil` | Called after the toast is dismissed |

Parameters must be written in this order when you pass several: `isPresented`, `icon`, `title`, `subtitle`, `iconColor`, `imageWidth`, `imageHeight`, `imageContentMode`, `textColor`, `subtitleColor`, `backgroundColor`, `maxWidth`, `cornerRadius`, `duration`, `isGlass`, `alignment`, `topPadding`, `bottomPadding`, `leadingPadding`, `trailingPadding`, `onDismiss`.

Top toasts slide down, bottom toasts slide up, and others scale in. On clear glass, text can be harder to read over busy backgrounds; use `isGlass: false` there.

## Loader

Shows a spinner and blocks interaction. On iOS the blocker covers the whole window, including navigation bar, tab bar and swipe-back.

```swift
@State private var isLoading = false

ContentView()
    .loader(isLoading: $isLoading)

ContentView()
    .loader(isLoading: $isLoading, message: "Loading…", tint: .blue, dimOpacity: 0.4)
```

| Parameter | Default |
|---|---|
| `message` | `nil` |
| `tint` | `.accentColor` |
| `dimOpacity` | `0.25` |

On macOS the loader covers the view it is attached to, so attach it to the window's root view. Menu commands and keyboard shortcuts are not blocked.

## Progress HUD

An MBProgressHUD-style spinner for `UIView` / `NSView`.

```swift
ProgressHudUtility.shared.showHUD(on: view)
ProgressHudUtility.shared.hideHUD(view: view)

// Or use MBProgressHUD directly
let hud = MBProgressHUD.showHUDAdded(to: view, animated: true)
hud.color = .black
hud.cornersRadius = 12
hud.hide(animated: true)
MBProgressHUD.hideAllHUDs(for: view, animated: true)
```

In SwiftUI, use [`.loader(isLoading:)`](#loader).

## Before/After slider

Compare two images with a draggable divider. Pass `UIImage` on iOS or `NSImage` on macOS.

```swift
BeforeAfterSliderView(beforeImage: before, afterImage: after)
    .frame(height: 300)

BeforeAfterSliderView(
    beforeImage: before,
    afterImage: after,
    beforeTitle: "Old",
    afterTitle: "New",
    initialPosition: 0.3,
    cornerRadius: 16,
    badgeColor: .blue,
    badgePosition: .top
)

// Custom badge positions
BeforeAfterSliderView(
    beforeImage: before,
    afterImage: after,
    badgePosition: .custom(
        before: UnitPoint(x: 0.2, y: 0.5),
        after: UnitPoint(x: 0.8, y: 0.5)
    )
)
```

| Parameter | Default | Description |
|---|---|---|
| `beforeTitle` / `afterTitle` | `"Before"` / `"After"` (localized) | Badge text |
| `initialPosition` | `0.5` | Starting divider position, `0...1` |
| `cornerRadius` | `24` | Corner radius |
| `badgeColor` | `.black.opacity(0.55)` | Badge background |
| `badgePosition` | `.bottom` | `.bottom`, `.top` or `.custom(before:after:)` |

For `.custom`, each `UnitPoint` is the **center** of a badge relative to the view (`x: 0` left, `1` right; `y: 0` top, `1` bottom). Keep values around `0.1…0.9` so badges are not clipped.

## Shimmer and breathing effects

Both start about 0.9 seconds after the view appears.

```swift
// Shimmer: a light band sweeps across the view
Text("Unlock Premium")
    .padding()
    .background(Color.blue)
    .cornerRadius(16)
    .shimmer(cornerRadius: 16)

.shimmer(cornerRadius: 16, duration: 1.2, pause: 0.5)

// Breathing: the view gently scales up and down
Image(systemName: "heart.fill")
    .breathing()

.breathing(scale: 1.1, duration: 0.8)

// Both: apply breathing last
Text("Continue")
    .padding()
    .background(Color.purple)
    .cornerRadius(16)
    .shimmer(cornerRadius: 16)
    .breathing()
```

| Modifier | Parameter | Default |
|---|---|---|
| `shimmer` | `cornerRadius` | required |
| | `duration` / `pause` | `1.6` / `0.9` |
| `breathing` | `scale` / `duration` | `1.05` / `1.1` |

### Gradient with built-in shimmer and breathing

```swift
Text("Upgrade")
    .padding()
    .addShimmerAndBreathingEffect(colors: [.purple, .blue], cornerRadius: 20)

Text("Static gradient")
    .padding()
    .addShimmerAndBreathingEffect(colors: [.orange, .pink],
                                  shimmer: false, breathing: false, scalingEffect: false)
```

| Parameter | Default |
|---|---|
| `colors` | required |
| `shimmerColors` | white highlights |
| `startPoint` / `endPoint` | `.leading` / `.trailing` |
| `cornerRadius` | `12` |
| `shimmer`, `breathing`, `scalingEffect` | `true` |
| `shimmerTimer` / `inOutTimer` | `2.4` / `1.08` seconds |
| `shimmerBlendMode` | `.overlay` |

## Gradient background

The view behind the modifier above. It fills the space it is given, and `shimmerColors` is required here.

```swift
GradientBackgroundView(
    colors: [.blue, .purple],
    shimmerColors: [.white.opacity(0.35), .clear]
)
.frame(height: 56)
```

It takes the same optional parameters as `addShimmerAndBreathingEffect`.

## Other SwiftUI modifiers

### Drop shadow

```swift
Text("Hello").dropShadow()
Text("Hello").dropShadow(color: .black.opacity(0.3), radius: 6, x: 0, y: 3)
```

### Slide-over screen

Slides a view in from the trailing edge while an optional item is set.

```swift
struct Detail: Identifiable {
    let id = UUID()
    let name: String
}

struct ListScreen: View {
    @State private var selected: Detail?

    var body: some View {
        Button("Open") { selected = Detail(name: "First") }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .slideOver(item: $selected, bgColor: .white) { item in
                VStack {
                    Text(item.name)
                    Button("Back") { selected = nil }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
    }
}
```

`duration` (default `0.25`) sets the animation length.

## UIKit and AppKit view helpers

Available on `UIView` and `NSView`.

```swift
// Host a SwiftUI view, pinned to the edges (inset expands it outward)
view.addHostedView(Text("From SwiftUI"))
view.addHostedView(Text("Larger"), inset: 8)

// Gradient inserted behind existing subviews
view.embedGradientBackground(colors: [.blue, .purple], cornerRadius: 16)

// Shadow that updates with light and dark mode
view.dropShadow(color: .black, opacity: 0.2, radius: 10)
view.dropShadow(color: .black, opacity: 0.15, darkOpacity: 0.5,
                radius: 8, offset: CGSize(width: 0, height: 4), cornerRadius: 12)
view.refreshDropShadow()
view.removeDropShadow()
```

## Colors

Hex strings must be `RRGGBB` or `RRGGBBAA`, with or without `#`. Other formats give a black fallback.

```swift
Color(hex: "#FF8000")
Color(hex: "#FF8000", alpha: 0.5)   // alpha applies to 6-digit hex
Color(hex: "#FF8000CC")             // 8-digit hex uses its own alpha

Color(r: 255, g: 128, b: 0)         // 0–255 values
Color(255, 128, 0, 0.5)             // red, green, blue, opacity

PlatformColor(hex: "#FF8000")       // UIColor or NSColor
```

## Toasts for UIKit (iOS)

```swift
Toast.text("Saved!", subtitle: "Your changes were synced").show()

Toast.default(image: UIImage(systemName: "checkmark.circle")!, title: "Done")
    .show(haptic: .success)

Toast.text("Later").show(after: 1)
```

### Configuration

```swift
let config = ToastConfiguration(
    direction: .bottom,                              // .top, .bottom, .center
    dismissBy: [.time(time: 3), .tap, .swipe(direction: .natural)],
    animationTime: 0.3,
    background: .color(),                            // dimmed backdrop, or .none
    allowToastOverlap: false
)

let style = ToastViewConfiguration(
    minHeight: 60,
    minWidth: 180,
    titleNumberOfLines: 2,
    subtitleNumberOfLines: 2,
    cornerRadius: 12
)

let toast = Toast.text("Styled", viewConfig: style, config: config)
toast.show()
toast.close()
```

Other options: `.longPress` dismissal, `enteringAnimation` / `exitingAnimation` (`.slide`, `.fade`, `.scale`, `.scaleAndSlide`, `.custom`), `attachTo:` a specific view, custom light and dark background colors, `NSAttributedString` titles, and `Toast.custom(view:)` with your own view conforming to the `ToastView` protocol.

### Queue

```swift
let queue = ToastQueue(toasts: [Toast.text("First"), Toast.text("Second")])
queue.enqueue(Toast.text("Third"))
queue.show()
```

## Floating toast window (macOS)

A text toast in its own floating panel, positioned on the **screen**. For a toast inside your app window, use the [SwiftUI toast](#toast-swiftui).

```swift
let toastController = ToastWindowController()

toastController.showToast(
    message: "Saved!",
    icon: Image(systemName: "checkmark.circle"),
    duration: 3,
    position: .bottomCenter(100),
    textColor: .white,
    viewBackGroundColor: .black
)
```

Positions: `.center`, `.topLeft(offset)`, `.topCenter(offset)`, `.topRight(offset)`, `.bottomLeft(offset)`, `.bottomCenter(offset)`, `.bottomRight(offset)`. Defaults: `duration` 3 seconds, `position` `.bottomCenter(100)`. Keep a reference to the controller.

## Growing text view

A text input that grows with its content up to a maximum number of lines.

### iOS

```swift
final class ChatViewController: UIViewController, GrowingTextViewDelegate {
    @IBOutlet weak var textView: GrowingTextView!

    override func viewDidLoad() {
        super.viewDidLoad()
        textView.growingDelegate = self
        textView.placeholder = "Type a message..."
        textView.maxNumberOfLines = 5          // default 6
        textView.minimumHeightConstrait = 48   // default 48
    }

    func textViewDidChange(_ textView: UITextView) {
        // react to typing
    }
}
```

### macOS

In Interface Builder, set the scroll view's class to `GrowingTextScrollView` and its text view's class to `PlaceholderTextView`.

```swift
final class ChatViewController: NSViewController, PlaceholderTextViewDelegate {
    @IBOutlet weak var scrollView: GrowingTextScrollView!
    @IBOutlet var textView: PlaceholderTextView!

    override func viewDidLoad() {
        super.viewDidLoad()
        scrollView.maxNumberOfLines = 6            // default 8
        scrollView.minimumHeightConstrait = 41     // default 41
        textView.placeholderText = "Type a message..."
        textView.enterDelegate = self
    }

    func didPressEnter(withText text: String) {
        // send the message
    }
}
```

`responderDelegate` reports when the text view gains or loses focus. Call `scrollView.recalculateHeight()` after setting text in code.

## Network monitoring

```swift
NetworkManager.shared.start()                 // call once, e.g. at launch

NetworkManager.shared.isConnected             // Bool
NetworkManager.shared.status                  // .wifi, .ethernet, .other, .disconnected
NetworkManager.shared.isExpensive             // cellular or hotspot

NotificationCenter.default.addObserver(
    forName: .networkStatusChanged, object: nil, queue: .main
) { _ in
    // connectivity changed
}
```

## Proxy monitoring

Watches the system proxy settings and shows a warning alert while a proxy is detected.

```swift
let monitor = ProxyMonitor()
monitor.startMonitoringProxySettings()
monitor.isEnableProxy                         // last detected state
monitor.passTaskToCancel(task: requestTask)   // cancelled if a proxy is found
monitor.stopMonitoringProxySettings()
```

On macOS, `monitor.isProxyEnabled()` can also be called directly.

## Foundation, UIKit and AppKit extensions

### String

```swift
"A very long file name".truncateName(maxLength: 10)   // "A very ..."
"abcdef".chunked(by: 2)                               // ["ab", "cd", "ef"]
"data:image/png;base64,AAAA".extractBase64()          // "AAAA"
"```json\n{}\n```".cleanedJsonString                  // "{}"
"<b>Bold</b>".convertHtml()                           // NSAttributedString
```

### Array and Sequence

```swift
let items = [1, 2, 3]
items[safe: 10]                                       // nil instead of a crash

let results = await items.asyncCompactMap { value -> String? in
    value > 1 ? "\(value)" : nil
}
```

### URL, Bundle and Encodable

```swift
URL(fileURLWithPath: "/tmp/averyveryverylongname.png").truncatedFileName(maxLength: 12)

Bundle.main.appVersion        // "1.2"
Bundle.main.buildNumber       // "45"
Bundle.main.fullVersion       // "1.2 (45)"

struct User: Encodable { let name: String }
User(name: "Sam").toDictionary()                      // ["name": "Sam"]
```

### Images

```swift
image.width
image.height
image.pngRepresentation
image.resize(withSize: CGSize(width: 100, height: 100))
image.resizeMaintainingAspectRatio(withSize: CGSize(width: 100, height: 100))  // aspect fill
try image.savePngTo(url: fileURL)

imageView.getDisplayedImageFrame()                    // frame of the aspect-fit image
```

### Drag and drop, photo picker

```swift
let image = await itemProvider.loadImage()            // PlatformImage?
```

### Table views

```swift
tableView.reloadVisibleCurrentRows()
```

### View controllers

```swift
parent.addChildViewControllerWithAnimation(child, to: containerView)   // slides in
child.removeChildFromNavigation()                                      // slides out

// macOS only: add without animation
parent.addChildViewControllerWithOutAnimation(child, to: containerView)
```

## macOS helper classes

| Class | What it does |
|---|---|
| `DraggableImageView` | Image view you can drag out as a PNG. A single click opens Quick Look, and clicking also saves a PNG copy to the Desktop. Create it from Interface Builder. |
| `QuickLookHandler` | Quick Look preview used by `DraggableImageView` |
| `NonClickableView` | Clicking it removes keyboard focus from the current control |
| `NoArrowKeysCollectionView` | Collection view that ignores arrow keys |

## Platform type aliases

| Alias | iOS | macOS |
|---|---|---|
| `PlatformView` | `UIView` | `NSView` |
| `PlatformViewController` | `UIViewController` | `NSViewController` |
| `PlatformImage` | `UIImage` | `NSImage` |
| `PlatformImageView` | `UIImageView` | `NSImageView` |
| `PlatformColor` | `UIColor` | `NSColor` |
| `PlatformTableView` | `UITableView` | `NSTableView` |
| `PlatformViewRepresentable` | `UIViewRepresentable` | `NSViewRepresentable` |

## Requirements

- Xcode with a Swift 6.0 or newer toolchain (Xcode 26 or newer for Liquid Glass)
- iOS 15+ / macOS 12+
