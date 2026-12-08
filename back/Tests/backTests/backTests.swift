@testable import back
import VaporTesting
import Testing
import Fluent
import JWT
import Foundation

@Suite("App Tests with DB", .serialized)
struct backTests {
    private func withApp(_ test: (Application) async throws -> ()) async throws {
        let app = try await Application.make(.testing)
        do {
            try await configure(app)
            try await app.autoMigrate()
            try await test(app)
            try await app.autoRevert()
        } catch {
            try? await app.autoRevert()
            try await app.asyncShutdown()
            throw error
        }
        try await app.asyncShutdown()
    }

    // MARK: - JWT & Request Helpers

    private func authHeaders(token: String) -> HTTPHeaders {
        var headers = HTTPHeaders()
        headers.add(name: .authorization, value: "Bearer \(token)")
        return headers
    }

    private func signToken(for userID: UUID) throws -> String {
        let payload = UserPayload(id: userID)
        let signer = JWTSigner.hs256(key: "SECRETKEY")
        return try signer.sign(payload)
    }

    @discardableResult
    private func registerUser(
        on app: Application,
        email: String = "test@example.com",
        password: String = "Password123!",
        firstName: String = "Test",
        lastName: String = "User",
        birthDate: Date = Date(timeIntervalSince1970: 946684800),
        sex: String = "male",
        height: Int = 180,
        weight: Int = 75,
        foodPreferenceIDs: [UUID]? = nil
    ) async throws -> UserResponseDTO {
        var createdUser: UserResponseDTO!
        let dto = CreateUserDTO(
            firstName: firstName,
            lastName: lastName,
            password: password,
            email: email,
            birthDate: birthDate,
            sex: sex,
            height: height,
            weight: weight,
            foodPreferenceIDs: foodPreferenceIDs
        )
        try await app.testing().test(.POST, "register", beforeRequest: { req async throws in
            try req.content.encode(dto)
        }, afterResponse: { res async throws in
            #expect(res.status == .ok)
            createdUser = try res.content.decode(UserResponseDTO.self)
        })
        return createdUser
    }

    private func loginUser(
        on app: Application,
        email: String = "test@example.com",
        password: String = "Password123!"
    ) async throws -> String {
        var token = ""
        let dto = LoginRequestDTO(email: email, password: password)
        try await app.testing().test(.POST, "login", beforeRequest: { req async throws in
            try req.content.encode(dto)
        }, afterResponse: { res async throws in
            #expect(res.status == .ok)
            let auth = try res.content.decode(AuthDTO.self)
            token = auth.token
        })
        return token
    }

    private func createAuthenticatedUser(
        on app: Application,
        email: String = "test@example.com",
        password: String = "Password123!"
    ) async throws -> (user: UserResponseDTO, token: String) {
        let user = try await registerUser(on: app, email: email, password: password)
        let token = try await loginUser(on: app, email: email, password: password)
        return (user, token)
    }

    // MARK: - Seed Helpers

    private func seedFoodGroup(on app: Application, token: String, name: String = "Proteins") async throws -> FoodGroupResponseDTO {
        var group: FoodGroupResponseDTO!
        let headers = authHeaders(token: token)
        try await app.testing().test(.POST, "food-groups", headers: headers, beforeRequest: { req async throws in
            try req.content.encode(CreateFoodGroupDTO(name: name))
        }, afterResponse: { res async throws in
            #expect(res.status == .ok)
            group = try res.content.decode(FoodGroupResponseDTO.self)
        })
        return group
    }

    private func seedFood(
        on app: Application,
        token: String,
        foodGroupID: UUID,
        name: String = "Chicken Breast",
        healthGrade: Int = 5,
        countingUnitName: String = "piece",
        countingUnitInG: Int = 150,
        proteinsPer100g: Int = 31,
        sugarsPer100g: Int = 0,
        fatsPer100g: Int = 4,
        caloriesPer100g: Int = 165
    ) async throws -> FoodResponseDTO {
        var food: FoodResponseDTO!
        let headers = authHeaders(token: token)
        let dto = CreateFoodDTO(
            name: name,
            healthGrade: healthGrade,
            countingUnitName: countingUnitName,
            countingUnitInG: countingUnitInG,
            proteinsPer100g: proteinsPer100g,
            sugarsPer100g: sugarsPer100g,
            fatsPer100g: fatsPer100g,
            caloriesPer100g: caloriesPer100g,
            foodGroupID: foodGroupID
        )
        try await app.testing().test(.POST, "foods", headers: headers, beforeRequest: { req async throws in
            try req.content.encode(dto)
        }, afterResponse: { res async throws in
            #expect(res.status == .ok)
            food = try res.content.decode(FoodResponseDTO.self)
        })
        return food
    }

    private func seedActivityCategory(
        on app: Application,
        token: String,
        name: String = "Cardio"
    ) async throws -> PhysicalActivityCategoryResponseDTO {
        var category: PhysicalActivityCategoryResponseDTO!
        let headers = authHeaders(token: token)
        try await app.testing().test(.POST, "physical-activity-categories", headers: headers, beforeRequest: { req async throws in
            try req.content.encode(CreatePhysicalActivityCategoryDTO(name: name))
        }, afterResponse: { res async throws in
            #expect(res.status == .ok)
            category = try res.content.decode(PhysicalActivityCategoryResponseDTO.self)
        })
        return category
    }

    private func seedActivitySubcategory(
        on app: Application,
        token: String,
        categoryID: UUID,
        name: String = "Running",
        zenGrade: Int = 4,
        calorieBurn: Int = 500
    ) async throws -> PhysicalActivitySubcategoryResponseDTO {
        var subcategory: PhysicalActivitySubcategoryResponseDTO!
        let headers = authHeaders(token: token)
        let dto = CreatePhysicalActivitySubcategoryDTO(
            name: name,
            zenGrade: zenGrade,
            calorieBurn: calorieBurn,
            categoryID: categoryID
        )
        try await app.testing().test(.POST, "physical-activity-subcategories", headers: headers, beforeRequest: { req async throws in
            try req.content.encode(dto)
        }, afterResponse: { res async throws in
            #expect(res.status == .ok)
            subcategory = try res.content.decode(PhysicalActivitySubcategoryResponseDTO.self)
        })
        return subcategory
    }

    // MARK: - Root & UserController Tests

    @Test("Test Gentle Coach")
    func testGentleCoach() async throws {
        try await withApp { app in
            try await app.testing().test(.GET, "", afterResponse: { res async in
                #expect(res.status == .ok)
                #expect(res.body.string == "Gentle Coach")
            })
        }
    }

    @Test("User register, login, profile, and updateProfile")
    func testUserAuthAndProfile() async throws {
        try await withApp { app in
            let (_, token) = try await createAuthenticatedUser(on: app, email: "alice@example.com")

            let headers = authHeaders(token: token)
            try await app.testing().test(.GET, "users/profile", headers: headers, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let profile = try res.content.decode(UserResponseDTO.self)
                #expect(profile.email == "alice@example.com")
                #expect(profile.firstName == "Test")
            })

            try await app.testing().test(.PUT, "users/profile", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(UpdateUserDTO(
                    firstName: "Alice",
                    lastName: nil,
                    email: nil,
                    password: nil,
                    sex: nil,
                    height: nil,
                    weight: 70,
                    foodPreferenceIDs: nil
                ))
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let updated = try res.content.decode(UserResponseDTO.self)
                #expect(updated.firstName == "Alice")
                #expect(updated.weight == 70)
            })

            try await app.testing().test(.GET, "users/profile", afterResponse: { res async in
                #expect(res.status == .unauthorized)
            })
        }
    }

    // MARK: - FoodGroupController Tests

    @Test("FoodGroup CRUD")
    func testFoodGroupCRUD() async throws {
        try await withApp { app in
            let (_, token) = try await createAuthenticatedUser(on: app, email: "fg@example.com")
            let headers = authHeaders(token: token)

            try await app.testing().test(.POST, "food-groups", beforeRequest: { req async throws in
                try req.content.encode(CreateFoodGroupDTO(name: "Unauth"))
            }, afterResponse: { res async in
                #expect(res.status == .unauthorized)
            })

            let created = try await seedFoodGroup(on: app, token: token, name: "Fruits")
            #expect(created.name == "Fruits")

            try await app.testing().test(.GET, "food-groups", afterResponse: { res async throws in
                #expect(res.status == .ok)
                let list = try res.content.decode([FoodGroupResponseDTO].self)
                #expect(list.count == 1)
            })

            try await app.testing().test(.GET, "food-groups/\(created.id)", afterResponse: { res async throws in
                #expect(res.status == .ok)
                let fetched = try res.content.decode(FoodGroupResponseDTO.self)
                #expect(fetched.id == created.id)
            })

            try await app.testing().test(.PUT, "food-groups/\(created.id)", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(UpdateFoodGroupDTO(name: "Fresh Fruits"))
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let updated = try res.content.decode(FoodGroupResponseDTO.self)
                #expect(updated.name == "Fresh Fruits")
            })

            try await app.testing().test(.DELETE, "food-groups/\(created.id)", headers: headers, afterResponse: { res async in
                #expect(res.status == .noContent)
            })

            try await app.testing().test(.GET, "food-groups/\(created.id)", afterResponse: { res async in
                #expect(res.status == .notFound)
            })
        }
    }

    // MARK: - FoodController Tests

    @Test("Food CRUD and query filtering")
    func testFoodCRUD() async throws {
        try await withApp { app in
            let (_, token) = try await createAuthenticatedUser(on: app, email: "food@example.com")
            let headers = authHeaders(token: token)
            let groupA = try await seedFoodGroup(on: app, token: token, name: "Group A")
            let groupB = try await seedFoodGroup(on: app, token: token, name: "Group B")

            let foodA = try await seedFood(on: app, token: token, foodGroupID: groupA.id, name: "Apple", healthGrade: 5)
            _ = try await seedFood(on: app, token: token, foodGroupID: groupB.id, name: "Oats", healthGrade: 4)

            try await app.testing().test(.GET, "foods?foodGroupID=\(groupA.id)", afterResponse: { res async throws in
                #expect(res.status == .ok)
                let filtered = try res.content.decode([FoodResponseDTO].self)
                #expect(filtered.count == 1)
                #expect(filtered.first?.name == "Apple")
            })

            try await app.testing().test(.GET, "foods/\(foodA.id)", afterResponse: { res async throws in
                #expect(res.status == .ok)
            })

            try await app.testing().test(.PUT, "foods/\(foodA.id)", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(UpdateFoodDTO(
                    name: "Green Apple",
                    healthGrade: nil,
                    countingUnitName: nil,
                    countingUnitInG: nil,
                    proteinsPer100g: nil,
                    sugarsPer100g: nil,
                    fatsPer100g: nil,
                    caloriesPer100g: nil,
                    foodGroupID: nil
                ))
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let updated = try res.content.decode(FoodResponseDTO.self)
                #expect(updated.name == "Green Apple")
            })

            try await app.testing().test(.DELETE, "foods/\(foodA.id)", headers: headers, afterResponse: { res async in
                #expect(res.status == .noContent)
            })
        }
    }

    // MARK: - MealController Tests

    @Test("Meal CRUD, nested foods, and nutritional/healthGrade totals")
    func testMealCRUDAndNestedFoods() async throws {
        try await withApp { app in
            let (_, token) = try await createAuthenticatedUser(on: app, email: "meal@example.com")
            let headers = authHeaders(token: token)
            let group = try await seedFoodGroup(on: app, token: token, name: "Core Foods")
            let rice = try await seedFood(
                on: app,
                token: token,
                foodGroupID: group.id,
                name: "White Rice",
                healthGrade: 3,
                countingUnitName: "cup",
                countingUnitInG: 100,
                proteinsPer100g: 3,
                sugarsPer100g: 0,
                fatsPer100g: 0,
                caloriesPer100g: 130
            )

            var createdMealID: UUID!
            let createDTO = CreateMealDTO(
                name: "Lunch",
                type: "lunch",
                date: Date(),
                foods: [
                    MealFoodInputDTO(foodID: rice.id, newFood: nil, quantityInUnits: 2, quantityInGrams: nil)
                ]
            )
            try await app.testing().test(.POST, "meals", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(createDTO)
            }, afterResponse: { res async throws in
                print("POST /meals status: \(res.status) | body: \(res.body.string)")
                #expect(res.status == .ok)
                let meal = try res.content.decode(MealResponseDTO.self)
                createdMealID = meal.id
                #expect(meal.items.count == 1)
                #expect(meal.totalCalories == 260)
                #expect(meal.totalProteins == 6)
                #expect(meal.totalHealthGrade == 3)
            })

            let mealID = try #require(createdMealID)

            let addedFood = try await seedFood(
                on: app,
                token: token,
                foodGroupID: group.id,
                name: "Salmon",
                healthGrade: 5,
                countingUnitName: "fillet",
                countingUnitInG: 200,
                proteinsPer100g: 25,
                sugarsPer100g: 0,
                fatsPer100g: 13,
                caloriesPer100g: 208
            )

            var firstItemID: UUID!
            try await app.testing().test(.POST, "meals/\(mealID)/foods", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(AddMealFoodDTO(foodID: addedFood.id, quantityInUnits: nil, quantityInGrams: 200))
            }, afterResponse: { res async throws in
                print("POST /meals/:mealID/foods status: \(res.status) | body: \(res.body.string)")
                #expect(res.status == .ok)
                let mealWithTwoFoods = try res.content.decode(MealResponseDTO.self)
                #expect(mealWithTwoFoods.items.count == 2)
                #expect(mealWithTwoFoods.totalCalories == 676)
                #expect(mealWithTwoFoods.totalHealthGrade == 4)
                firstItemID = mealWithTwoFoods.items.first?.id
            })

            let itemID = try #require(firstItemID)

            try await app.testing().test(.PUT, "meals/\(mealID)/foods/\(itemID)", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(UpdateMealFoodDTO(quantityInUnits: nil, quantityInGrams: 100))
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let updatedMeal = try res.content.decode(MealResponseDTO.self)
                #expect(updatedMeal.totalCalories == 546)
            })

            try await app.testing().test(.DELETE, "meals/\(mealID)/foods/\(itemID)", headers: headers, afterResponse: { res async in
                #expect(res.status == .noContent)
            })

            try await app.testing().test(.PUT, "meals/\(mealID)", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(UpdateMealDTO(name: "Late Lunch", type: nil, date: nil))
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let updated = try res.content.decode(MealResponseDTO.self)
                #expect(updated.name == "Late Lunch")
            })

            try await app.testing().test(.GET, "meals/\(mealID)", headers: headers, afterResponse: { res async in
                #expect(res.status == .ok)
            })

            try await app.testing().test(.GET, "meals", headers: headers, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let meals = try res.content.decode([MealResponseDTO].self)
                #expect(meals.count == 1)
            })

            try await app.testing().test(.DELETE, "meals/\(mealID)", headers: headers, afterResponse: { res async in
                #expect(res.status == .noContent)
            })
        }
    }

    // MARK: - DailyCalorieGoalController Tests

    @Test("DailyCalorieGoal CRUD and user isolation")
    func testDailyCalorieGoalCRUD() async throws {
        try await withApp { app in
            let (_, tokenA) = try await createAuthenticatedUser(on: app, email: "goalA@example.com")
            let (_, tokenB) = try await createAuthenticatedUser(on: app, email: "goalB@example.com")
            let headersA = authHeaders(token: tokenA)
            let headersB = authHeaders(token: tokenB)

            var created: DailyCalorieGoalResponseDTO!
            let dto = CreateDailyCalorieGoalDTO(name: "Cut", date: Date(), calorieTarget: 2200)
            try await app.testing().test(.POST, "daily-calorie-goals", headers: headersA, beforeRequest: { req async throws in
                try req.content.encode(dto)
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                created = try res.content.decode(DailyCalorieGoalResponseDTO.self)
                #expect(created.calorieTarget == 2200)
            })

            try await app.testing().test(.GET, "daily-calorie-goals", headers: headersA, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let list = try res.content.decode([DailyCalorieGoalResponseDTO].self)
                #expect(list.count == 1)
            })

            try await app.testing().test(.GET, "daily-calorie-goals/\(created.id)", headers: headersB, afterResponse: { res async in
                #expect(res.status == .notFound)
            })

            try await app.testing().test(.PUT, "daily-calorie-goals/\(created.id)", headers: headersA, beforeRequest: { req async throws in
                try req.content.encode(UpdateDailyCalorieGoalDTO(name: "Lean Cut", date: nil, calorieTarget: 2100))
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let updated = try res.content.decode(DailyCalorieGoalResponseDTO.self)
                #expect(updated.calorieTarget == 2100)
            })

            try await app.testing().test(.DELETE, "daily-calorie-goals/\(created.id)", headers: headersA, afterResponse: { res async in
                #expect(res.status == .noContent)
            })
        }
    }

    // MARK: - WeightGoalController Tests

    @Test("WeightGoal CRUD")
    func testWeightGoalCRUD() async throws {
        try await withApp { app in
            let (_, token) = try await createAuthenticatedUser(on: app, email: "wg@example.com")
            let headers = authHeaders(token: token)

            var created: WeightGoalResponseDTO!
            let dto = CreateWeightGoalDTO(
                name: "Target Weight",
                startDate: Date(),
                endDate: Date().addingTimeInterval(86400 * 30),
                weightKg: 72
            )
            try await app.testing().test(.POST, "weight-goals", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(dto)
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                created = try res.content.decode(WeightGoalResponseDTO.self)
                #expect(created.weightKg == 72)
            })

            try await app.testing().test(.GET, "weight-goals", headers: headers, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let list = try res.content.decode([WeightGoalResponseDTO].self)
                #expect(list.count == 1)
            })

            try await app.testing().test(.GET, "weight-goals/\(created.id)", headers: headers, afterResponse: { res async in
                #expect(res.status == .ok)
            })

            try await app.testing().test(.PUT, "weight-goals/\(created.id)", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(UpdateWeightGoalDTO(name: nil, startDate: nil, endDate: nil, weightKg: 70))
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let updated = try res.content.decode(WeightGoalResponseDTO.self)
                #expect(updated.weightKg == 70)
            })

            try await app.testing().test(.DELETE, "weight-goals/\(created.id)", headers: headers, afterResponse: { res async in
                #expect(res.status == .noContent)
            })
        }
    }

    // MARK: - PhysicalActivityCategoryController & SubcategoryController Tests

    @Test("PhysicalActivityCategory and Subcategory CRUD")
    func testActivityCategoriesAndSubcategories() async throws {
        try await withApp { app in
            let (_, token) = try await createAuthenticatedUser(on: app, email: "actcat@example.com")
            let headers = authHeaders(token: token)

            let category = try await seedActivityCategory(on: app, token: token, name: "Strength")
            let subcategory = try await seedActivitySubcategory(on: app, token: token, categoryID: category.id, name: "Weightlifting")

            try await app.testing().test(.GET, "physical-activity-categories", afterResponse: { res async throws in
                #expect(res.status == .ok)
                let cats = try res.content.decode([PhysicalActivityCategoryResponseDTO].self)
                #expect(cats.count == 1)
            })

            try await app.testing().test(.GET, "physical-activity-subcategories?categoryID=\(category.id)", afterResponse: { res async throws in
                #expect(res.status == .ok)
                let subs = try res.content.decode([PhysicalActivitySubcategoryResponseDTO].self)
                #expect(subs.count == 1)
                #expect(subs.first?.id == subcategory.id)
            })

            try await app.testing().test(.PUT, "physical-activity-subcategories/\(subcategory.id)", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(UpdatePhysicalActivitySubcategoryDTO(
                    name: "Powerlifting",
                    zenGrade: nil,
                    calorieBurn: nil,
                    categoryID: nil
                ))
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let updated = try res.content.decode(PhysicalActivitySubcategoryResponseDTO.self)
                #expect(updated.name == "Powerlifting")
            })

            try await app.testing().test(.DELETE, "physical-activity-subcategories/\(subcategory.id)", headers: headers, afterResponse: { res async in
                #expect(res.status == .noContent)
            })

            try await app.testing().test(.PUT, "physical-activity-categories/\(category.id)", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(UpdatePhysicalActivityCategoryDTO(name: "Strength Training"))
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
            })

            try await app.testing().test(.DELETE, "physical-activity-categories/\(category.id)", headers: headers, afterResponse: { res async in
                #expect(res.status == .noContent)
            })
        }
    }
    
    @Test("Create meal with both existing food and inline newFood")
        func testCreateMealWithExistingAndNewFood() async throws {
            try await withApp { app in
                let (_, token) = try await createAuthenticatedUser(on: app, email: "mixedmeal@example.com")
                let headers = authHeaders(token: token)
                let group = try await seedFoodGroup(on: app, token: token, name: "Mixed Group")
                let existingFood = try await seedFood(
                    on: app,
                    token: token,
                    foodGroupID: group.id,
                    name: "Brown Rice",
                    healthGrade: 4,
                    countingUnitName: "cup",
                    countingUnitInG: 100,
                    proteinsPer100g: 5,
                    sugarsPer100g: 1,
                    fatsPer100g: 2,
                    caloriesPer100g: 120
                )

                let inlineNewFood = CreateFoodDTO(
                    name: "Avocado",
                    healthGrade: 5,
                    countingUnitName: "half",
                    countingUnitInG: 100,
                    proteinsPer100g: 2,
                    sugarsPer100g: 1,
                    fatsPer100g: 15,
                    caloriesPer100g: 160,
                    foodGroupID: group.id
                )

                let createDTO = CreateMealDTO(
                    name: "Mixed Lunch",
                    type: "lunch",
                    date: Date(),
                    foods: [
                        MealFoodInputDTO(foodID: existingFood.id, newFood: nil, quantityInUnits: nil, quantityInGrams: 100),
                        MealFoodInputDTO(foodID: nil, newFood: inlineNewFood, quantityInUnits: nil, quantityInGrams: 100)
                    ]
                )

                try await app.testing().test(.POST, "meals", headers: headers, beforeRequest: { req async throws in
                    try req.content.encode(createDTO)
                }, afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let meal = try res.content.decode(MealResponseDTO.self)
                    #expect(meal.items.count == 2)
                    #expect(meal.totalCalories == 280)
                    #expect(meal.totalProteins == 7)
                    #expect(meal.totalFats == 17)
                    #expect(meal.totalSugars == 2)
                    // Weighted avg health grade: (4 * 100 + 5 * 100) / 200 = 4.5 -> rounded to 5
                    #expect(meal.totalHealthGrade == 5)
                })

                try await app.testing().test(.GET, "foods", afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let allFoods = try res.content.decode([FoodResponseDTO].self)
                    #expect(allFoods.contains(where: { $0.name == "Avocado" }))
                })
            }
        }
    
    @Test("Goals user isolation, not-found handling, and multiple goals")
        func testGoalsIsolationAndEdgeCases() async throws {
            try await withApp { app in
                let (_, tokenA) = try await createAuthenticatedUser(on: app, email: "goalsA@example.com")
                let (_, tokenB) = try await createAuthenticatedUser(on: app, email: "goalsB@example.com")
                let headersA = authHeaders(token: tokenA)
                let headersB = authHeaders(token: tokenB)

                // 1. User A creates a WeightGoal
                var weightGoal: WeightGoalResponseDTO!
                let wgDTO = CreateWeightGoalDTO(
                    name: "Bulk",
                    startDate: Date(),
                    endDate: Date().addingTimeInterval(86400 * 60),
                    weightKg: 80
                )
                try await app.testing().test(.POST, "weight-goals", headers: headersA, beforeRequest: { req async throws in
                    try req.content.encode(wgDTO)
                }, afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    weightGoal = try res.content.decode(WeightGoalResponseDTO.self)
                })

                // User B should not see, update, or delete User A's WeightGoal
                try await app.testing().test(.GET, "weight-goals/\(weightGoal.id)", headers: headersB, afterResponse: { res async in
                    #expect(res.status == .notFound)
                })
                try await app.testing().test(.PUT, "weight-goals/\(weightGoal.id)", headers: headersB, beforeRequest: { req async throws in
                    try req.content.encode(UpdateWeightGoalDTO(name: "Hacked", startDate: nil, endDate: nil, weightKg: nil))
                }, afterResponse: { res async in
                    #expect(res.status == .notFound)
                })
                try await app.testing().test(.DELETE, "weight-goals/\(weightGoal.id)", headers: headersB, afterResponse: { res async in
                    #expect(res.status == .notFound)
                })

                // 2. Multiple PhysicalActivityGoals with different metrics for User A
                let stepGoalDTO = CreatePhysicalActivityGoalDTO(
                    name: "Daily Steps",
                    startDate: Date(),
                    endDate: Date().addingTimeInterval(86400 * 14),
                    dailyTarget: 10000,
                    metric: "steps"
                )
                let activeMinutesDTO = CreatePhysicalActivityGoalDTO(
                    name: "Active Minutes",
                    startDate: Date(),
                    endDate: Date().addingTimeInterval(86400 * 14),
                    dailyTarget: 45,
                    metric: "minutes"
                )

                try await app.testing().test(.POST, "physical-activity-goals", headers: headersA, beforeRequest: { req async throws in
                    try req.content.encode(stepGoalDTO)
                }, afterResponse: { res async in
                    #expect(res.status == .ok)
                })
                try await app.testing().test(.POST, "physical-activity-goals", headers: headersA, beforeRequest: { req async throws in
                    try req.content.encode(activeMinutesDTO)
                }, afterResponse: { res async throws in
                    #expect(res.status == .ok)
                })

                try await app.testing().test(.GET, "physical-activity-goals", headers: headersA, afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let goals = try res.content.decode([PhysicalActivityGoalResponseDTO].self)
                    #expect(goals.count == 2)
                })

                // User B sees 0 activity goals
                try await app.testing().test(.GET, "physical-activity-goals", headers: headersB, afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let goals = try res.content.decode([PhysicalActivityGoalResponseDTO].self)
                    #expect(goals.isEmpty)
                })

                // 3. Non-existent UUID returns 404
                let missingID = UUID()
                try await app.testing().test(.GET, "daily-calorie-goals/\(missingID)", headers: headersA, afterResponse: { res async in
                    #expect(res.status == .notFound)
                })
                try await app.testing().test(.DELETE, "weight-goals/\(missingID)", headers: headersA, afterResponse: { res async in
                    #expect(res.status == .notFound)
                })
                try await app.testing().test(.DELETE, "physical-activity-goals/\(missingID)", headers: headersA, afterResponse: { res async in
                    #expect(res.status == .notFound)
                })
            }
        }

    // MARK: - PhysicalActivityGoalController & PhysicalActivityController Tests

    @Test("PhysicalActivityGoal and PhysicalActivity CRUD")
    func testActivityGoalsAndActivities() async throws {
        try await withApp { app in
            let (_, token) = try await createAuthenticatedUser(on: app, email: "act@example.com")
            let headers = authHeaders(token: token)

            var goal: PhysicalActivityGoalResponseDTO!
            let goalDTO = CreatePhysicalActivityGoalDTO(
                name: "Weekly Steps",
                startDate: Date(),
                endDate: Date().addingTimeInterval(86400 * 7),
                dailyTarget: 10000,
                metric: "steps"
            )
            try await app.testing().test(.POST, "physical-activity-goals", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(goalDTO)
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                goal = try res.content.decode(PhysicalActivityGoalResponseDTO.self)
            })

            try await app.testing().test(.GET, "physical-activity-goals", headers: headers, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let list = try res.content.decode([PhysicalActivityGoalResponseDTO].self)
                #expect(list.count == 1)
            })

            try await app.testing().test(.PUT, "physical-activity-goals/\(goal.id)", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(UpdatePhysicalActivityGoalDTO(
                    name: nil,
                    startDate: nil,
                    endDate: nil,
                    dailyTarget: 12000,
                    metric: nil
                ))
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
            })

            try await app.testing().test(.DELETE, "physical-activity-goals/\(goal.id)", headers: headers, afterResponse: { res async in
                #expect(res.status == .noContent)
            })

            let category = try await seedActivityCategory(on: app, token: token, name: "Endurance")
            let subcategory = try await seedActivitySubcategory(on: app, token: token, categoryID: category.id, name: "Cycling")

            var activity: PhysicalActivityResponseDTO!
            let activityDTO = CreatePhysicalActivityDTO(
                name: "Morning Ride",
                date: Date(),
                durationSeconds: 3600,
                caloriesBurned: 600,
                subcategoryID: subcategory.id
            )
            try await app.testing().test(.POST, "physical-activities", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(activityDTO)
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                activity = try res.content.decode(PhysicalActivityResponseDTO.self)
                #expect(activity.caloriesBurned == 600)
            })

            try await app.testing().test(.GET, "physical-activities", headers: headers, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let list = try res.content.decode([PhysicalActivityResponseDTO].self)
                #expect(list.count == 1)
            })

            try await app.testing().test(.PUT, "physical-activities/\(activity.id)", headers: headers, beforeRequest: { req async throws in
                try req.content.encode(UpdatePhysicalActivityDTO(
                    name: "Evening Ride",
                    date: nil,
                    durationSeconds: nil,
                    caloriesBurned: 650,
                    subcategoryID: nil
                ))
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let updated = try res.content.decode(PhysicalActivityResponseDTO.self)
                #expect(updated.caloriesBurned == 650)
            })

            try await app.testing().test(.DELETE, "physical-activities/\(activity.id)", headers: headers, afterResponse: { res async in
                #expect(res.status == .noContent)
            })
        }
    }
}
