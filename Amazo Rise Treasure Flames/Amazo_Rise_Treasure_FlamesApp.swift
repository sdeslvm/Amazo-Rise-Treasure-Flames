//
//  Amazo_Rise_Treasure_FlamesApp.swift
//  Amazo Rise Treasure Flames


import SwiftUI

@main
struct Amazo_Rise_Treasure_FlamesApp: App {
    @UIApplicationDelegateAdaptor(AmazoRiseAppDelegate.self) private var appDelegate
    var body: some Scene {
        WindowGroup {
            AmazoRiseGameInitialView()
        }
    }
}
