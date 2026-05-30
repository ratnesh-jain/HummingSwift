//
//  File.swift
//  HummingSwift
//
//  Created by Ratnesh Jain on 30/05/26.
//

import Foundation
import SQLiteData

@Table
struct User: Codable, Identifiable, Sendable {
    let id: UUID
    let name: String
    let email: String
}

extension User {
    static func migrate(using migrator: inout DatabaseMigrator) throws {
        migrator.registerMigration("Create users table") { database in
            try database.create(table: Self.tableName) { t in
                t.column("id", .text).primaryKey()
                t.column("name", .text).notNull()
                t.column("email", .text).notNull()
            }
        }
    }
}
