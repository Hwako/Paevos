//
//  PaevosApp.swift
//  Paevos
//
//  Created by Hamza Wako on 8/26/26.
//

import SwiftUI
import FirebaseCore
import Foundation

@main
struct PaevosApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    init() {
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] != "1" {
            FirebaseApp.configure()
        }
    }

    private var isDesignVerification: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains { $0.hasSuffix("-v5") }
        #else
        false
        #endif
    }

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding || isDesignVerification {
                PremiumExperience()
            } else {
                OnboardingView()
            }
        }
    }
}
