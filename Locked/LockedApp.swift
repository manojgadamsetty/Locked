//
//  LockedApp.swift
//  Locked
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import SwiftUI
import CoreData

@main
struct LockedApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
