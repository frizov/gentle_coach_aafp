import NIOSSL
import Fluent
import FluentMySQLDriver
import Vapor
import Gatekeeper
import FluentSQLiteDriver

/// configures your application
func configure(_ app: Application) async throws {
    // uncomment to serve files from /Public folder
    // app.middleware.use(FileMiddleware(publicDirectory: app.directory.publicDirectory))

    if app.environment == .testing {
        app.databases.use(.sqlite(.memory), as: .sqlite)
    } else {
        app.databases.use(DatabaseConfigurationFactory.mysql(
            hostname: Environment.get("DATABASE_HOST") ?? "localhost",
            port: Environment.get("DATABASE_PORT").flatMap(Int.init(_:)) ?? MySQLConfiguration.ianaPortNumber,
            username: Environment.get("DATABASE_USERNAME") ?? "root",
            password: Environment.get("DATABASE_PASSWORD") ?? "",
            database: Environment.get("DATABASE_NAME") ?? "gentle_coach",
            tlsConfiguration: nil
        ), as: .mysql)
    }

    app.caches.use(.memory)
    
    if app.environment != .testing {
        app.gatekeeper.config = .init(maxRequests: 100, per: .minute)
        app.middleware.use(GatekeeperMiddleware())
    }
  
    // ADD MIGRATIONS HERE !!!!!!!!!!
    app.migrations.add(CreateUser())
    app.migrations.add(CreateFoodGroup())
    app.migrations.add(CreateFoodPreference())
    app.migrations.add(CreatePhysicalActivityCategory())
    app.migrations.add(CreateFood())
    app.migrations.add(CreateMeal())
    app.migrations.add(CreateDailyCalorieGoal())
    app.migrations.add(CreateWeightGoal())
    app.migrations.add(CreatePhysicalActivityGoal())
    app.migrations.add(CreatePhysicalActivitySubcategory())
    app.migrations.add(CreateMealFood())
    app.migrations.add(CreateUserFoodPreference())
    app.migrations.add(CreatePhysicalActivity())
    
    // configure URL decoder to use ISO 8601 format
    let decoderConfiguration = URLEncodedFormDecoder(
        configuration: .init(dateDecodingStrategy: .iso8601)
    )
    ContentConfiguration.global.use(urlDecoder: decoderConfiguration)

    app.http.server.configuration.port = 8081
    
    let corsMiddleware = CORSMiddleware(
        configuration: CORSMiddleware.Configuration(
            allowedOrigin: .all,
            allowedMethods: [.GET, .POST, .PUT, .PATCH, .DELETE, .OPTIONS],
            allowedHeaders: [.accept, .authorization, .contentType, .origin]
        )
    )
    
    if app.environment != .testing {
        app.middleware.use(corsMiddleware)
    }

    // register routes
    try routes(app)
}
