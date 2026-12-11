# Gentle Coach API Documentation

RESTful API specification for **Gentle Coach**, documenting the endpoints actively consumed by the SwiftUI iOS client (`gentle_coach_app`).

- **Base URL (Local Development):** `http://localhost:8081`
- **Content-Type:** `application/json`
- **Date Format:** ISO-8601 (`YYYY-MM-DDTHH:mm:ssZ`)
- **Authentication:** Bearer JWT (`Authorization: Bearer <token>`)

---

## Table of Contents

1. [Authentication & User Profile](#1-authentication--user-profile)
2. [Nutrition & Meals](#2-nutrition--meals)
3. [Physical Activities](#3-physical-activities)
4. [Goals & Planning](#4-goals--planning)
5. [Smart Notifications](#5-smart-notifications)

---

## 1. Authentication & User Profile

### `POST /register`
Register a new user account.
- **Auth Required:** No
- **Request Body (`CreateUserDTO`):**
  ```json
  {
    "firstName": "Filip",
    "lastName": "Rizov",
    "password": "secretPassword",
    "email": "filip@example.com",
    "birthDate": "1995-05-15T00:00:00Z",
    "sex": "Male",
    "height": 180,
    "weight": 75,
    "foodPreferenceIDs": ["550e8400-e29b-41d4-a716-446655440000"]
  }
  ```
- **Response (`200 OK` - `UserResponseDTO`):**
  ```json
  {
    "id": "550e8400-e29b-41d4-a716-446655440001",
    "firstName": "Filip",
    "lastName": "Rizov",
    "email": "filip@example.com",
    "birthDate": "1995-05-15T00:00:00Z",
    "sex": "Male",
    "height": 180,
    "weight": 75,
    "accountStatus": true,
    "createdAt": "2026-12-11T18:00:00Z"
  }
  ```

---

### `POST /login`
Authenticate a user and receive an HS256 JWT token.
- **Auth Required:** No
- **Request Body (`LoginRequestDTO`):**
  ```json
  {
    "email": "filip@example.com",
    "password": "secretPassword"
  }
  ```
- **Response (`200 OK` - `AuthDTO`):**
  ```json
  {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
  ```

---

### `GET /users/profile`
Fetch the authenticated user's profile.
- **Auth Required:** Yes (`Bearer <token>`)
- **Response (`200 OK` - `UserResponseDTO`):** Returns the user object shown in `POST /register`.

---

### `PUT /users/profile`
Update the authenticated user's profile fields and food preferences. All fields are optional.
- **Auth Required:** Yes (`Bearer <token>`)
- **Request Body (`UpdateUserDTO`):**
  ```json
  {
    "firstName": "Filip",
    "lastName": "Rizov",
    "email": "filip@example.com",
    "password": "newPassword123",
    "sex": "Male",
    "height": 180,
    "weight": 74,
    "foodPreferenceIDs": ["550e8400-e29b-41d4-a716-446655440000"]
  }
  ```
- **Response (`200 OK` - `UserResponseDTO`):** Updated user profile object.

---

## 2. Nutrition & Meals

### `GET /food-groups`
Retrieve all available food groups.
- **Auth Required:** No
- **Response (`200 OK` - `[FoodGroupResponseDTO]`):**
  ```json
  [
    {
      "id": "44444444-4444-4444-8444-444444444401",
      "name": "Proteins & Legumes"
    }
  ]
  ```

---

### `GET /foods`
Retrieve all available foods, optionally filtered by food group.
- **Auth Required:** No
- **Query Parameters:**
  - `foodGroupID` *(UUID, optional)*: Filter foods belonging to a specific food group.
- **Response (`200 OK` - `[FoodResponseDTO]`):**
  ```json
  [
    {
      "id": "55555555-5555-4555-8555-555555555501",
      "name": "Free-Range Eggs",
      "healthGrade": 4,
      "countingUnitName": "egg",
      "countingUnitInG": 60,
      "proteinsPer100g": 13,
      "sugarsPer100g": 0,
      "fatsPer100g": 10,
      "caloriesPer100g": 141,
      "foodGroupID": "44444444-4444-4444-8444-444444444401"
    }
  ]
  ```

---

### `GET /meals`
List all meals logged by the authenticated user, including computed macro totals and weighted health grades.
- **Auth Required:** Yes (`Bearer <token>`)
- **Response (`200 OK` - `[MealResponseDTO]`):**
  ```json
  [
    {
      "id": "66666666-6666-4666-8666-666666666601",
      "name": "Morning Oats & Eggs",
      "type": "Breakfast",
      "date": "2026-12-11T08:30:00Z",
      "userID": "550e8400-e29b-41d4-a716-446655440001",
      "totalCalories": 350,
      "totalProteins": 21,
      "totalFats": 16,
      "totalSugars": 2,
      "totalHealthGrade": 4,
      "items": [
        {
          "id": "77777777-7777-4777-8777-777777777701",
          "foodID": "55555555-5555-4555-8555-555555555501",
          "foodName": "Free-Range Eggs",
          "quantityInUnits": 2,
          "quantityInGrams": 120,
          "calories": 169,
          "proteins": 16,
          "fats": 12,
          "sugars": 0
        }
      ]
    }
  ]
  ```

---

### `POST /meals`
Create a new meal with existing foods and/or inline custom foods.
- **Auth Required:** Yes (`Bearer <token>`)
- **Request Body (`CreateMealDTO`):**
  > For each entry in `foods`, provide either `foodID` (an existing food) or `newFood` (to create a custom food inline), along with `quantityInUnits` and/or `quantityInGrams`.
  ```json
  {
    "name": "Morning Oats & Eggs",
    "type": "Breakfast",
    "date": "2026-12-11T08:30:00Z",
    "foods": [
      {
        "foodID": "55555555-5555-4555-8555-555555555501",
        "quantityInUnits": 2,
        "quantityInGrams": null
      },
      {
        "newFood": {
          "name": "Homemade Granola",
          "healthGrade": 4,
          "countingUnitName": "bowl",
          "countingUnitInG": 50,
          "proteinsPer100g": 10,
          "sugarsPer100g": 12,
          "fatsPer100g": 14,
          "caloriesPer100g": 420,
          "foodGroupID": "44444444-4444-4444-8444-444444444402"
        },
        "quantityInGrams": 50
      }
    ]
  }
  ```
- **Response (`200 OK` - `MealResponseDTO`):** The created meal with calculated nutrition totals.

---

### `DELETE /meals/{mealID}`
Delete a meal belonging to the authenticated user.
- **Auth Required:** Yes (`Bearer <token>`)
- **Path Parameters:** `mealID` *(UUID)*
- **Response (`204 No Content`)**

---

## 3. Physical Activities

### `GET /physical-activity-categories`
Retrieve all physical activity categories.
- **Auth Required:** No
- **Response (`200 OK` - `[PhysicalActivityCategoryResponseDTO]`):**
  ```json
  [
    {
      "id": "11111111-1111-4111-8111-111111111101",
      "name": "Mindful & Mobility"
    }
  ]
  ```

---

### `GET /physical-activity-subcategories`
Retrieve physical activity subcategories (including their **Zen Grade** and hourly calorie burn), optionally filtered by category.
- **Auth Required:** No
- **Query Parameters:**
  - `categoryID` *(UUID, optional)*: Filter subcategories by parent category ID.
- **Response (`200 OK` - `[PhysicalActivitySubcategoryResponseDTO]`):**
  ```json
  [
    {
      "id": "22222222-2222-4222-8222-222222222202",
      "name": "Restorative Yoga",
      "zenGrade": 10,
      "calorieBurn": 180,
      "categoryID": "11111111-1111-4111-8111-111111111101"
    }
  ]
  ```

---

### `GET /physical-activities`
List all physical activity sessions logged by the authenticated user.
- **Auth Required:** Yes (`Bearer <token>`)
- **Response (`200 OK` - `[PhysicalActivityResponseDTO]`):**
  ```json
  [
    {
      "id": "88888888-8888-4888-8888-888888888801",
      "name": "Evening Yoga Flow",
      "date": "2026-12-11T17:00:00Z",
      "durationSeconds": 1800,
      "caloriesBurned": 90,
      "userID": "550e8400-e29b-41d4-a716-446655440001",
      "subcategoryID": "22222222-2222-4222-8222-222222222202"
    }
  ]
  ```

---

### `POST /physical-activities`
Log a new physical activity session.
- **Auth Required:** Yes (`Bearer <token>`)
- **Request Body (`CreatePhysicalActivityDTO`):**
  ```json
  {
    "name": "Evening Yoga Flow",
    "date": "2026-12-11T17:00:00Z",
    "durationSeconds": 1800,
    "caloriesBurned": 90,
    "subcategoryID": "22222222-2222-4222-8222-222222222202"
  }
  ```
- **Response (`200 OK` - `PhysicalActivityResponseDTO`)**

---

### `PUT /physical-activities/{activityID}`
Update an existing physical activity session. All fields are optional.
- **Auth Required:** Yes (`Bearer <token>`)
- **Path Parameters:** `activityID` *(UUID)*
- **Request Body (`UpdatePhysicalActivityDTO`):**
  ```json
  {
    "name": "Extended Yoga Flow",
    "date": "2026-12-11T17:00:00Z",
    "durationSeconds": 2400,
    "caloriesBurned": 120,
    "subcategoryID": "22222222-2222-4222-8222-222222222202"
  }
  ```
- **Response (`200 OK` - `PhysicalActivityResponseDTO`)**

---

### `DELETE /physical-activities/{activityID}`
Delete a logged physical activity session.
- **Auth Required:** Yes (`Bearer <token>`)
- **Path Parameters:** `activityID` *(UUID)*
- **Response (`204 No Content`)**

---

## 4. Goals & Planning

### Weight Goals

#### `GET /weight-goals`
Retrieve all weight goals for the authenticated user.
- **Auth Required:** Yes (`Bearer <token>`)
- **Response (`200 OK` - `[WeightGoalResponseDTO]`):**
  ```json
  [
    {
      "id": "99999999-9999-4999-8999-999999999901",
      "name": "Spring Wellness Target",
      "startDate": "2026-12-01T00:00:00Z",
      "endDate": "2027-03-01T00:00:00Z",
      "weightKg": 72,
      "userID": "550e8400-e29b-41d4-a716-446655440001"
    }
  ]
  ```

#### `POST /weight-goals`
Create a new weight goal.
- **Auth Required:** Yes (`Bearer <token>`)
- **Request Body (`CreateWeightGoalDTO`):**
  ```json
  {
    "name": "Spring Wellness Target",
    "startDate": "2026-12-01T00:00:00Z",
    "endDate": "2027-03-01T00:00:00Z",
    "weightKg": 72
  }
  ```
- **Response (`200 OK` - `WeightGoalResponseDTO`)**

#### `PUT /weight-goals/{goalID}`
Update an existing weight goal.
- **Auth Required:** Yes (`Bearer <token>`)
- **Path Parameters:** `goalID` *(UUID)*
- **Request Body (`UpdateWeightGoalDTO`):** Optional `name`, `startDate`, `endDate`, `weightKg`.
- **Response (`200 OK` - `WeightGoalResponseDTO`)**

#### `DELETE /weight-goals/{goalID}`
Delete a weight goal.
- **Auth Required:** Yes (`Bearer <token>`)
- **Path Parameters:** `goalID` *(UUID)*
- **Response (`204 No Content`)**

---

### Daily Calorie Goals

#### `GET /daily-calorie-goals`
Retrieve all daily calorie goals for the authenticated user.
- **Auth Required:** Yes (`Bearer <token>`)
- **Response (`200 OK` - `[DailyCalorieGoalResponseDTO]`):**
  ```json
  [
    {
      "id": "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa",
      "name": "Balanced Nourishment",
      "date": "2026-12-11T00:00:00Z",
      "calorieTarget": 2100,
      "userID": "550e8400-e29b-41d4-a716-446655440001"
    }
  ]
  ```

#### `POST /daily-calorie-goals`
Create a new daily calorie goal.
- **Auth Required:** Yes (`Bearer <token>`)
- **Request Body (`CreateDailyCalorieGoalDTO`):**
  ```json
  {
    "name": "Balanced Nourishment",
    "date": "2026-12-11T00:00:00Z",
    "calorieTarget": 2100
  }
  ```
- **Response (`200 OK` - `DailyCalorieGoalResponseDTO`)**

#### `PUT /daily-calorie-goals/{goalID}`
Update an existing daily calorie goal.
- **Auth Required:** Yes (`Bearer <token>`)
- **Path Parameters:** `goalID` *(UUID)*
- **Request Body (`UpdateDailyCalorieGoalDTO`):** Optional `name`, `date`, `calorieTarget`.
- **Response (`200 OK` - `DailyCalorieGoalResponseDTO`)**

#### `DELETE /daily-calorie-goals/{goalID}`
Delete a daily calorie goal.
- **Auth Required:** Yes (`Bearer <token>`)
- **Path Parameters:** `goalID` *(UUID)*
- **Response (`204 No Content`)**

---

### Physical Activity Goals

#### `GET /physical-activity-goals`
Retrieve all physical activity goals for the authenticated user.
- **Auth Required:** Yes (`Bearer <token>`)
- **Response (`200 OK` - `[PhysicalActivityGoalResponseDTO]`):**
  ```json
  [
    {
      "id": "bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb",
      "name": "Daily Mindful Movement",
      "startDate": "2026-12-01T00:00:00Z",
      "endDate": "2026-12-31T00:00:00Z",
      "dailyTarget": 30,
      "metric": "minutes",
      "userID": "550e8400-e29b-41d4-a716-446655440001"
    }
  ]
  ```

#### `POST /physical-activity-goals`
Create a new physical activity goal.
- **Auth Required:** Yes (`Bearer <token>`)
- **Request Body (`CreatePhysicalActivityGoalDTO`):**
  ```json
  {
    "name": "Daily Mindful Movement",
    "startDate": "2026-12-01T00:00:00Z",
    "endDate": "2026-12-31T00:00:00Z",
    "dailyTarget": 30,
    "metric": "minutes"
  }
  ```
- **Response (`200 OK` - `PhysicalActivityGoalResponseDTO`)**

#### `PUT /physical-activity-goals/{goalID}`
Update an existing physical activity goal.
- **Auth Required:** Yes (`Bearer <token>`)
- **Path Parameters:** `goalID` *(UUID)*
- **Request Body (`UpdatePhysicalActivityGoalDTO`):** Optional `name`, `startDate`, `endDate`, `dailyTarget`, `metric`.
- **Response (`200 OK` - `PhysicalActivityGoalResponseDTO`)**

#### `DELETE /physical-activity-goals/{goalID}`
Delete a physical activity goal.
- **Auth Required:** Yes (`Bearer <token>`)
- **Path Parameters:** `goalID` *(UUID)*
- **Response (`204 No Content`)**

---

## 5. Smart Notifications

### `GET /notifications`
Dynamically evaluates the authenticated user's daily nutrition, physical activity, and active goals for the current day, returning tailored reminders, encouragements, and milestone alerts.
- **Auth Required:** Yes (`Bearer <token>`)
- **Response (`200 OK` - `[InternalNotificationDTO]`):**
  ```json
  [
    {
      "id": "movement-milestone-bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb",
      "type": "milestone",
      "category": "movement",
      "title": "Movement Goal Reached!",
      "message": "Congratulations! You reached 100% of your Daily Mindful Movement target (30/30 min).",
      "progressPercentage": 100
    },
    {
      "id": "calorie-close-aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa",
      "type": "encouragement",
      "category": "calories",
      "title": "So Close to Your Target",
      "message": "Don't get discouraged! You're only 150 calories away from your daily goal.",
      "progressPercentage": 92
    }
  ]
  ```
  - `type`: `"reminder"` | `"encouragement"` | `"milestone"`
  - `category`: `"movement"` | `"calories"` | `"weight"`
  - `progressPercentage`: `0–100` (or `null` for weight check-ins)