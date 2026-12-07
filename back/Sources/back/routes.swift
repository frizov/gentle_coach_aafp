import Fluent
import Vapor

func routes(_ app: Application) throws {
    app.get { req async in
        "Gentle Coach"
    }
    
    try app.register(collection: TodoController())
}
