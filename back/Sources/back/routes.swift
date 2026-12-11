import Fluent
import Vapor

func routes(_ app: Application) throws {
    app.get { req async in
        "Gentle Coach"
    }
    
    try app.register(collection: UserController())
    try app.register(collection: DailyCalorieGoalController())
    try app.register(collection: WeightGoalController())
    try app.register(collection: FoodGroupController())
    try app.register(collection: FoodController())
    try app.register(collection: MealController())
    try app.register(collection: PhysicalActivityCategoryController())
    try app.register(collection: PhysicalActivitySubcategoryController())
    try app.register(collection: PhysicalActivityGoalController())
    try app.register(collection: PhysicalActivityController())
    try app.register(collection: NotificationController())
}
