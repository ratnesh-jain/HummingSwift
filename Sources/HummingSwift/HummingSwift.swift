// The Swift Programming Language
// https://docs.swift.org/swift-book

import Dependencies
import Foundation
import Hummingbird
import SQLiteData
import Logging

@main
struct App {
    static func main() async throws {
        let router = Router()
        let logger = Logger(label: "humming-swift-app")
        
        try prepareDependencies {
            try $0.bootstrapeDatabase(logger: logger)
        }
        
        router.get("/health") { request, context -> Response in
            return .init(status: .ok)
        }
        
        router.post("/user") { request, context -> Response in
            let user = try await request.decode(as: User.self, context: context)
            @Dependency(\.defaultDatabase) var database
            try await database.write { db in
                try User.upsert { user }.execute(db)
            }
            let encoded = try JSONEncoder().encode(user)
            return .init(status: .ok, body: .init(byteBuffer: .init(data: encoded)))
        }
        
        router.get("/users") { request, context -> Response in
            @Dependency(\.defaultDatabase) var database
            let users = try await database.read { db in
                try User.fetchAll(db)
            }
            let encoded = try JSONEncoder().encode(users)
            return .init(status: .ok, body: .init(byteBuffer: .init(data: encoded)))
        }
        
        let application = Application(router: router, configuration: .init(address: .hostname("0.0.0.0", port: 8000)))
        
        try await application.runService()
    }
}
