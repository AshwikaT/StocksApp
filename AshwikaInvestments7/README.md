
# Stocks Demo – SwiftUI MVVM (Code Drop)

This zip contains all Swift files you need for the high‑school stocks demo,
**not** the full `.xcodeproj`. Creating a new SwiftUI iOS app project in Xcode
and dropping these in is usually easier and safer than generating an Xcode
project automatically.

## How to use

1. Open Xcode and create a new project:
   - iOS > App
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Give it any name (for example: `StocksDemo`).

2. In the new project:
   - Delete the auto‑generated `ContentView.swift`.
   - Drag all the `.swift` files from this folder into the Xcode project
     (make sure "Copy items if needed" is checked).

3. Replace the app's entry view with `ContentView` (already provided here):
   - In `YourAppNameApp.swift`, make sure the body looks like this:

     ```swift
     import SwiftUI

     @main
     struct YourAppNameApp: App {
         var body: some Scene {
             WindowGroup {
                 ContentView()
             }
         }
     }
     ```

     (Xcode generates something basically identical by default. You usually
     won't have to change much.)

4. Add your FinancialModelingPrep API key:
   - Open `APIKeys.swift`.
   - Replace:

     ```swift
     static let fmp = "REPLACE_WITH_YOUR_FMP_API_KEY"
     ```

     with your real key string from the FMP website.

5. Run on a simulator or a real iPhone:
   - Select a simulator (or your device) at the top.
   - Press **Run** ▶︎.

You should see:
- A header row with Dow / S&P 500 / Nasdaq mock cards.
- A “Market Movers” list with rounded stock cards.
- Pull‑to‑refresh, search, and auto‑refresh every 30 seconds.
