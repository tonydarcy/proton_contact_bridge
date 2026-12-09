//
//  Database.swift
//  Runner
//
//  Created by christoph on 25.08.2026.
//

import Foundation
import OSLog

enum DatabaseError: Error {
    case groupNotAvailable
}

enum Database {
    // Sideloaders (SideStore, iloader) append the team ID to the bundle ID and
    // create the app group from it, so derive the group from the running bundle.
    // For the extension, drop its last component to get the main app's ID.
    private static let appGroupIdentifier: String = {
        var id = Bundle.main.bundleIdentifier ?? "ch.cbue.protonContactBridge"
        if Bundle.main.bundleURL.pathExtension == "appex" {
            id = id.components(separatedBy: ".").dropLast().joined(separator: ".")
        }
        return "group.\(id)"
    }()
    private static let databaseFilename = "contact_bridge.db"
    private static let logger = Logger(
        subsystem: "ch.cbue.protonContactBridge",
        category: "Database"
    )
    
    static func url() throws -> URL {
        Self.logger.debug("Resolving database path")
        guard let containerURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: Self.appGroupIdentifier
        ) else {
            Self.logger.error(
                "Shared App Group container is unavailable"
            )
            throw DatabaseError.groupNotAvailable
        }
        return containerURL.appendingPathComponent(Self.databaseFilename)
    }
}
