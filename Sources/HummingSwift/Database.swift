//
//  File.swift
//  HummingSwift
//
//  Created by Ratnesh Jain on 30/05/26.
//

import Dependencies
import Foundation
import SQLiteData
import Logging

extension DependencyValues {
    mutating func bootstrapeDatabase(logger: Logger) throws {
        var configuration = Configuration()
        configuration.prepareDatabase { db in
            db.trace(options: .profile) {
                logger.info("\($0.expandedDescription)")
            }
        }
        
        let database = try SQLiteData.defaultDatabase(configuration: configuration)
        
        var migrator = DatabaseMigrator()
        
        try User.migrate(using: &migrator)
        
        try migrator.migrate(database)
        
        self.defaultDatabase = database
    }
}
