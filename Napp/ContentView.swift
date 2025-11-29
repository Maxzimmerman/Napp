//
//  ContentView.swift
//  Napp
//
//  Created by Max Zimmermann on 29/11/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var controller = SleepController()
    
    var body: some View {
        FrameView(controller: controller)  // <-- pass controller
            .ignoresSafeArea()
    }
}

#Preview {
    ContentView()
}
