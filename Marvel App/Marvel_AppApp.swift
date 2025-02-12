//
//  Marvel_AppApp.swift
//  Marvel App
//
//  Created by Matheus Abrahão on 12/02/25.
//

import SwiftUI

@main
struct Marvel_AppApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
