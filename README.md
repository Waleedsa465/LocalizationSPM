# Localization_Swift

A Swift Package with runtime localization utilities plus UIKit, AppKit and SwiftUI helpers for iOS and macOS.

- **Platforms:** iOS 15+, macOS 12+
- **Swift tools version:** 6.0

## Contents

- [What's inside](#whats-inside)
- [Installation](#installation)
- [Localization](#localization)
- [Toast (SwiftUI)](#toast-swiftui)
- [Web sheet (iOS)](#web-sheet-ios)
- [Loader](#loader)
- [Progress HUD](#progress-hud)
- [Before/After slider](#beforeafter-slider)
- [Shimmer and breathing effects](#shimmer-and-breathing-effects)
- [Gradient background](#gradient-background)
- [Other SwiftUI modifiers](#other-swiftui-modifiers)
- [UIKit and AppKit view helpers](#uikit-and-appkit-view-helpers)
- [Colors](#colors)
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
| Web sheet | `.webSheet(...)` as a sheet, full screen or push, with retry and custom buttons | ✅ | – |
| Loader | `.loader(isLoading:)` that blocks interaction | ✅ | ✅ |
| Progress HUD | `ProgressHudUtility`, `MBProgressHUD` | ✅ | ✅ |
| Before/After slider | `BeforeAfterSliderView` | ✅ | ✅ |
| Effects | `.shimmer`, `.breathing`, `.addShimmerAndBreathingEffect` | ✅ | ✅ |
| Gradient background | `GradientBackgroundView`, `embedGradientBackground` | ✅ | ✅ |
| View helpers | `dropShadow`, `slideOver`, `addHostedView` | ✅ | ✅ |
| Colors | Hex and 0–255 initializers | ✅ | ✅ |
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

One modifier, `.toast(...)`, for iPhone, iPad and Mac. The toast animates in, dismisses itself, and can also be tapped to dismiss. By default it appears at the top.

- **iOS:** appears inside the view you attach it to. Attach it to the screen's root view.
- **macOS:** aligns to the **whole app window**, even when attached to a sidebar or detail view.

In this section:

- [Show a toast](#show-a-toast)
- [Images and icons](#images-and-icons)
- [Position](#position)
- [Colors and shape](#colors-and-shape)
- [Duration and dismissal](#duration-and-dismissal)
- [Success, error and other messages](#success-error-and-other-messages)
- [After an async task](#after-an-async-task)
- [With sheets and web sheets](#with-sheets-and-web-sheets)
- [In a UIKit app](#in-a-uikit-app)
- [Moving from the old toasts](#moving-from-the-old-toasts)
- [Toast parameters](#toast-parameters)

### Show a toast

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

```swift
// 1. Title only
.toast(isPresented: $showToast, title: "Copied")

// 2. Title and subheading
.toast(isPresented: $showToast, title: "Saved", subtitle: "Your changes are safe.")

// 3. Translated text (texts are shown exactly as you pass them)
.toast(isPresented: $showToast, title: Localized("Saved"), subtitle: Localized("Your changes are safe."))
```

### Images and icons

```swift
// 4. Image and title (title is vertically centered with the image)
.toast(isPresented: $showToast, icon: Image("photo"), title: "Uploaded")

// 5. Image, title and subheading
.toast(isPresented: $showToast, icon: Image("photo"), title: "Uploaded", subtitle: "1 photo")

// 6. SF Symbol (use .fit so it is not cropped)
.toast(isPresented: $showToast, icon: Image(systemName: "checkmark.circle.fill"),
       title: "Done", iconColor: .green, imageContentMode: .fit)

// 7. Small icon
.toast(isPresented: $showToast, icon: Image(systemName: "wifi.slash"), title: "No connection",
       imageWidth: 24, imageHeight: 24, imageContentMode: .fit)
```

### Position

```swift
// 8. Top (default), with 40 pt from the top
.toast(isPresented: $showToast, title: "Top", topPadding: 40)

// 9. Center
.toast(isPresented: $showToast, title: "Center", alignment: .center)

// 10. Bottom, with 60 pt from the bottom
.toast(isPresented: $showToast, title: "Bottom", alignment: .bottom, bottomPadding: 60)

// 11. Corner
.toast(isPresented: $showToast, title: "Corner", alignment: .topTrailing,
       topPadding: 16, trailingPadding: 16)
```

Top toasts slide down, bottom toasts slide up, and others scale in.

### Colors and shape

```swift
// 12. Without glass: white card with a drop shadow
.toast(isPresented: $showToast, title: "Saved", isGlass: false)

// 13. Custom colors without glass
.toast(isPresented: $showToast, title: "Error", subtitle: "Try again", textColor: .white,
       subtitleColor: .white.opacity(0.8), backgroundColor: .red, isGlass: false)

// 14. Wider, with smaller corners
.toast(isPresented: $showToast, title: "A longer message that needs more room",
       maxWidth: 480, cornerRadius: 16)
```

On clear glass, text can be harder to read over busy backgrounds; use `isGlass: false` there.

### Duration and dismissal

```swift
// 15. Longer duration, with a callback
.toast(isPresented: $showToast, title: "Syncing", duration: 5,
       onDismiss: { print("dismissed") })

// 16. Stays until tapped
.toast(isPresented: $showToast, title: "Tap to close", duration: 0)
```

```swift
// 17. Close it from code
Button("Hide") { showToast = false }
```

If the title or subtitle changes while the toast is showing, it updates and its time starts again.

### Success, error and other messages

Use one toast for every message on a screen:

```swift
// 18. One toast, many messages
enum AppToast {
    case saved, copied, failed(String)

    var title: String {
        switch self {
        case .saved: return "Saved"
        case .copied: return "Copied"
        case .failed: return "Something went wrong"
        }
    }

    var subtitle: String? {
        if case .failed(let reason) = self { return reason }
        return nil
    }

    var icon: Image {
        switch self {
        case .saved: return Image(systemName: "checkmark.circle.fill")
        case .copied: return Image(systemName: "doc.on.doc.fill")
        case .failed: return Image(systemName: "xmark.octagon.fill")
        }
    }

    var color: Color {
        if case .failed = self { return .red }
        return .green
    }
}

struct EditorView: View {
    @State private var toast = AppToast.saved
    @State private var showToast = false

    var body: some View {
        VStack {
            Button("Save") { show(.saved) }
            Button("Copy") { show(.copied) }
            Button("Fail") { show(.failed("No connection")) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .toast(isPresented: $showToast, icon: toast.icon, title: toast.title, subtitle: toast.subtitle,
               iconColor: toast.color, imageWidth: 28, imageHeight: 28, imageContentMode: .fit)
    }

    private func show(_ newToast: AppToast) {
        toast = newToast
        showToast = true
    }
}
```

### After an async task

```swift
// 19. Loader first, then a toast
struct UploadView: View {
    let upload: () async throws -> Void
    @State private var isLoading = false
    @State private var showToast = false
    @State private var message = ""

    var body: some View {
        Button("Upload") {
            Task {
                isLoading = true
                do {
                    try await upload()
                    message = "Uploaded"
                } catch {
                    message = error.localizedDescription
                }
                isLoading = false
                showToast = true
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .loader(isLoading: $isLoading)
        .toast(isPresented: $showToast, title: message)
    }
}
```

### With sheets and web sheets

On iOS a sheet covers the toast of the screen behind it. To show a toast on a sheet, attach it to the sheet's content:

```swift
// 20. Toast inside a sheet
.sheet(isPresented: $showSheet) {
    Button("Copy") { showToast = true }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .toast(isPresented: $showToast, title: "Copied")
}
```

```swift
// 21. Toast after a web sheet closes (iOS)
.webSheet(isPresented: $showSheet, title: "Terms of Use", link: "https://example.com/terms",
          onDismiss: { showToast = true })
.toast(isPresented: $showToast, title: "Thanks for reading")
```

### In a UIKit app

`.toast(...)` is a SwiftUI modifier. Use it in the SwiftUI view you host:

```swift
// 22. SwiftUI screen in a UIKit app
let screen = UIHostingController(rootView: ContentView())
navigationController?.pushViewController(screen, animated: true)
```

### Moving from the old toasts

`Toast`, `ToastQueue` and `ToastWindowController` were removed. Use `.toast(...)` instead:

| Old | New |
|---|---|
| `Toast.text("Saved").show()` | `.toast(isPresented: $showToast, title: "Saved")` |
| `Toast.text("Saved", subtitle: "Synced").show()` | `.toast(isPresented: $showToast, title: "Saved", subtitle: "Synced")` |
| `Toast.default(image: image, title: "Done").show()` | `.toast(isPresented: $showToast, icon: Image(uiImage: image), title: "Done")` |
| `ToastConfiguration(direction: .bottom)` | `alignment: .bottom` |
| `dismissBy: [.time(time: 4)]` | `duration: 4` |
| `toast.close()` | `showToast = false` |
| `ToastWindowController().showToast(message: "Saved")` | `.toast(isPresented: $showToast, title: "Saved")`, inside the app window |
| `ToastQueue` | No replacement; use one toast for every message, as in example 18 |

### Toast parameters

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
| `alignment` | `.top` | Any SwiftUI `Alignment` |
| `topPadding`, `bottomPadding`, `leadingPadding`, `trailingPadding` | `20` | Space from each side |
| `onDismiss` | `nil` | Called after the toast is dismissed |

Parameters must be written in this order when you pass several: `isPresented`, `icon`, `title`, `subtitle`, `iconColor`, `imageWidth`, `imageHeight`, `imageContentMode`, `textColor`, `subtitleColor`, `backgroundColor`, `maxWidth`, `cornerRadius`, `duration`, `isGlass`, `alignment`, `topPadding`, `bottomPadding`, `leadingPadding`, `trailingPadding`, `onDismiss`.

## Web sheet (iOS)

Shows a web page (terms, privacy policy, support…) with a spinner, a retry screen and your own buttons. It can open as a sheet, full screen, or pushed like a normal screen.

By default it is a sheet with a back arrow on the left that closes it, no grabber, and no swipe down to close.

- [Open a page](#open-a-page)
- [Sheet, full screen or push](#sheet-full-screen-or-push)
- [Close button, grabber and swipe](#close-button-grabber-and-swipe)
- [Colors and texts](#colors-and-texts)
- [Top and bottom buttons](#top-and-bottom-buttons)
- [Button handlers](#button-handlers)
- [Page behind the bars](#page-behind-the-bars)
- [Loading and errors](#loading-and-errors)
- [Full example](#full-example)
- [Web sheet parameters](#web-sheet-parameters)

### Open a page

```swift
// 1. One page
Button("Terms of Use") { showTerms = true }
    .webSheet(isPresented: $showTerms, title: "Terms of Use", link: AppConstants.termsOfUseLink)
```

For several pages, define them once in your app:

```swift
extension WebSheetPage {
    static let terms = WebSheetPage(title: "Terms of Use", link: AppConstants.termsOfUseLink)
    static let privacy = WebSheetPage(title: "Privacy Policy", link: AppConstants.privacyLink)
}
```

```swift
// 2. Several pages with one modifier
struct SettingsView: View {
    @State private var page: WebSheetPage?

    var body: some View {
        VStack {
            Button("Terms of Use") { page = .terms }
            Button("Privacy Policy") { page = .privacy }
        }
        .webSheet(page: $page)
    }
}
```

```swift
// 3. Run code after it closes
.webSheet(page: $page, onDismiss: { print("closed") })

// 4. Translated title (titles are shown exactly as you pass them)
.webSheet(isPresented: $showTerms, title: Localized("Terms of Use"), link: AppConstants.termsOfUseLink)
```

### Sheet, full screen or push

```swift
// 5. Sheet (default)
.webSheet(page: $page)

// 6. Full screen
.webSheet(page: $page, presentation: .fullScreen)

// 7. Push
.webSheet(page: $page, presentation: .push)
```

```swift
// 8. Push from your own NavigationLink
NavigationLink("Terms of Use") {
    WebSheet(page: .terms, presentation: .push)
}

// 9. Inside your own sheet
.sheet(isPresented: $showTerms) {
    WebSheet(title: "Terms of Use", link: AppConstants.termsOfUseLink)
}
```

`.push` needs a `NavigationStack` around the view (`NavigationView` on iOS 15). Put the modifier outside any `List` or lazy stack:

```swift
NavigationStack {
    List {
        Button("Terms of Use") { page = .terms }
    }
    .webSheet(page: $page, presentation: .push)
}
```

### Close button, grabber and swipe

```swift
// 10. Old style: "Done" on the right, grabber, swipe down
.webSheet(page: $page, style: .classic)

// 11. Old style with your color
.webSheet(page: $page, style: .classic(tint: .purple))

// 12. X instead of the back arrow
.webSheet(page: $page, style: WebSheetStyle(closeButton: .dismissX))

// 13. Close button on the other side
.webSheet(page: $page, style: WebSheetStyle(closeButton: .dismissX.placed(.topTrailing)))

// 14. Your own close button
.webSheet(page: $page, style: WebSheetStyle(
    closeButton: WebSheetButton("Cancel", placement: .topLeading) { sheet in
        print("cancelled")
        sheet.dismiss()
    }
))

// 15. Show the grabber and allow swipe down
.webSheet(page: $page, style: WebSheetStyle(showsGrabber: true, allowsSwipeToDismiss: true))

// 16. No close button, swipe down only
.webSheet(page: $page, style: WebSheetStyle(closeButton: nil, showsGrabber: true, allowsSwipeToDismiss: true))

// 17. Push with swipe back
.webSheet(page: $page, presentation: .push, style: WebSheetStyle(allowsSwipeToDismiss: true))
```

| | Sheet | Full screen | Push |
|---|---|---|---|
| `closeButton` | Shown | Shown | Shown, unless swipe back is on |
| `showsGrabber` | iOS 16+ | – | – |
| `allowsSwipeToDismiss` | Swipe down | – | Swipe back, with the system back button instead of `closeButton` |
| No buttons at all | Swipe down always works | A back arrow is added | The system back button is shown |

### Colors and texts

```swift
// 18. Color of the buttons and spinner
.webSheet(page: $page, style: WebSheetStyle(tint: .purple))

// 19. Your own error texts
.webSheet(page: $page, style: WebSheetStyle(
    errorMessage: "No connection. Check your internet.",
    retryTitle: "Reload"
))
```

To use one style everywhere, define it once:

```swift
// 20. Shared style
extension WebSheetStyle {
    static var app: WebSheetStyle { WebSheetStyle(tint: .purple, closeButton: .dismissX) }
}
```

```swift
.webSheet(page: $page, style: .app)
```

### Top and bottom buttons

```swift
// 21. Ready-made buttons, at the bottom
.webSheet(page: $page, buttons: [.goBack, .goForward, .reload, .openInBrowser])

// 22. Move a ready-made button to the top
.webSheet(page: $page, buttons: [.reload.placed(.topTrailing)])

// 23. Your own icon button at the top right
.webSheet(page: $page, buttons: [
    WebSheetButton("Copy link", systemImage: "doc.on.doc") { sheet in
        UIPasteboard.general.url = sheet.currentURL
    }
])

// 24. Your own text button at the bottom
.webSheet(page: $page, buttons: [
    WebSheetButton("Accept", placement: .bottom) { sheet in
        UserDefaults.standard.set(true, forKey: "accepted")
        sheet.dismiss()
    }
])

// 25. Disabled until the page has loaded
.webSheet(page: $page, buttons: [
    WebSheetButton("Accept", placement: .bottom, isEnabled: { $0.state == .loaded }) { sheet in
        sheet.dismiss()
    }
])
```

| Ready-made button | Does | Place |
|---|---|---|
| `.dismissChevron` | Closes, back arrow | Top left |
| `.dismissX` | Closes, X | Top left |
| `.done` | Closes, "Done" | Top right |
| `.goBack` / `.goForward` | Previous / next web page; disabled when there is none | Bottom |
| `.reload` | Reloads, or tries again after an error | Bottom |
| `.openInBrowser` | Opens the current page in the default browser | Bottom |

- **Placement:** `.topLeading`, `.topTrailing` (default for your own buttons) or `.bottom`.
- **Label:** with `systemImage` the symbol is shown and the title is read by VoiceOver. Without it the title is shown.

### Button handlers

Every handler receives the open page, whichever way it was presented.

| Call | Does |
|---|---|
| `dismiss()` | Closes the page |
| `reload()` | Reloads, or tries again after an error |
| `goBack()` / `goForward()` | Moves through visited web pages |
| `openInBrowser()` | Opens the current page in the default browser |

| Read | Value |
|---|---|
| `currentURL` | The page being shown, which changes when the user follows links |
| `page` | The `WebSheetPage` you passed |
| `state` | `.loading`, `.loaded` or `.failed` |
| `canGoBack` / `canGoForward` | Whether there is a page to go to |

### Page behind the bars

On iOS 26 and newer the page fills the screen and the glass buttons float over it. The title and glass turn light or dark to match the web page. On older versions the page stays between the bars.

```swift
// 26. Keep the page between the bars on every version
.webSheet(page: $page, style: WebSheetStyle(extendsBehindBars: false))
```

### Loading and errors

| Case | What the user sees |
|---|---|
| Loading | Spinner |
| Loaded | The web page |
| No connection, server down or wrong domain | Error text and Try Again |
| Empty link, or a link without `https://` | Error text and Try Again |
| `http://` link | Error text and Try Again, unless your app has an App Transport Security exception |
| 404 or 500 from the server | The website's own error page |
| A tapped link fails after the page has loaded | The page stays visible |

### Full example

```swift
// 27. Everything together
struct AcceptTermsView: View {
    @State private var showTerms = false
    @State private var accepted = false

    var body: some View {
        Button(accepted ? "Terms accepted" : "Read the terms") { showTerms = true }
            .webSheet(
                isPresented: $showTerms,
                title: "Terms of Use",
                link: AppConstants.termsOfUseLink,
                presentation: .fullScreen,
                style: WebSheetStyle(tint: .purple, closeButton: .dismissX),
                buttons: [
                    .goBack,
                    .goForward,
                    .reload,
                    WebSheetButton("Copy link", systemImage: "doc.on.doc", placement: .topTrailing) { sheet in
                        UIPasteboard.general.url = sheet.currentURL
                    },
                    WebSheetButton("Accept", placement: .bottom, isEnabled: { $0.state == .loaded }) { sheet in
                        accepted = true
                        sheet.dismiss()
                    }
                ],
                onDismiss: { print("closed") }
            )
    }
}
```

### Web sheet parameters

`.webSheet(...)`, in this order:

| Parameter | Default | Description |
|---|---|---|
| `isPresented`, `title`, `link` | required | Opens one page |
| `page` | required | Use instead of the three above, for several pages |
| `presentation` | `.sheet` | `.sheet`, `.fullScreen` or `.push` |
| `style` | `.standard` | See below |
| `buttons` | `[]` | Extra top and bottom buttons |
| `onDismiss` | `nil` | Called after it closes |

`WebSheetStyle(...)`, in this order:

| Option | Default | Description |
|---|---|---|
| `tint` | `.accentColor` | Buttons and spinner |
| `closeButton` | `.dismissChevron` | Any `WebSheetButton`, or `nil` for none |
| `showsGrabber` | `false` | Sheets only, iOS 16+ |
| `allowsSwipeToDismiss` | `false` | Swipe down, or swipe back for `.push` |
| `extendsBehindBars` | `true` | iOS 26+ |
| `errorMessage` | `Localized("This page could not be loaded.")` | |
| `retryTitle` | `Localized("Try Again")` | |

To translate the built-in texts, add these keys to your strings files: `Done`, `Close`, `Back`, `Forward`, `Reload`, `Open in Browser`, `Try Again`, `This page could not be loaded.`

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
