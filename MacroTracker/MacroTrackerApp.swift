//
//  MacroTrackerApp.swift
//  MacroTracker
//
//  Created by VOLKAN TOPUZ on 1.12.2026.
//

import SwiftUI

@main
struct MacroTrackerApp: App {
    @AppStorage("appTheme") private var appTheme: String = "system"
    
    var selectedColorScheme: ColorScheme? {
        switch appTheme {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }
    
    var body: some Scene {
        WindowGroup {
            SplashView()
                .preferredColorScheme(selectedColorScheme)
        }
    }
}
