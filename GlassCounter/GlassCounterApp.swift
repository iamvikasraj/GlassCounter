//
//  GlassCounterApp.swift
//  GlassCounter
//
//  Created by Vikas Raj Yadav on 28/07/25.
//

import SwiftUI

@main
struct GlassCounterApp: App {
    var body: some Scene {
        WindowGroup {
            ArchiveScreen()
                .preferredColorScheme(.light)
        }
    }
}

private struct ArchiveScreen: View {
    var body: some View {
        ArchiveButton()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                LinearGradient(
                    colors: [
                        Color(red: 0.93, green: 0.93, blue: 0.92),
                        Color(red: 0.80, green: 0.83, blue: 0.87)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            }
    }
}

#Preview("Archive Button") {
    ArchiveScreen()
        .preferredColorScheme(.light)
}
