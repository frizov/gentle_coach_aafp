# gentle_coach_aafp

**Gentle Coach** is the final solo project for the **Advanced Apple Foundation Program (AAFP)**, built to demonstrate full-stack Swift development using **SwiftUI** for the iOS frontend and **Vapor** for the backend.

## Self-Imposed Design Decisions

Beyond the core project requirements—centering on a nutrition and exercise theme—I set a few personal constraints to push my technical and creative skills further:

* **Zero Custom Images (100% Native Apple Aesthetics):** I chose not to use any raster images or external assets. Instead, the entire visual experience relies on native Apple **SF Symbols**, system typography, custom animations, and a carefully crafted color harmony built entirely within SwiftUI.
* **Silent by Design:** While sound effects weren't specified in the guidelines, I kept the app intentionally silent due to time constraints—though subtle audio feedback is something I would love to explore in future iterations.
* **A Kind Approach to Wellness:** Above all, I wanted Gentle Coach to feel supportive and non-judgmental, treating the user with kindness as they track their nutrition and physical activity.

## Technologies & Architecture

* **Frontend:** SwiftUI (iOS), utilizing native animations, SF Symbols, and local notifications.
* **Backend:** Vapor (Swift server-side framework) handling API routing, authentication, and business logic.
* **Database:** MySQL for local relational data persistence.

## Design & System Modeling

Before writing code, the application was planned and modeled end-to-end:

* **UI/UX Design:** Prototyped and designed in **Figma**, focusing on calm color palettes and clear visual hierarchy.
* **UML Modeling:** Defined user workflows and authentication boundaries through a formal **Use Case Diagram** (covering meal/exercise logging, custom foods, long-term goal tracking, and report exports)[cite: 3].
* **Database Architecture (Merise):** Designed using the Merise methodology—progressing from a Conceptual Data Model (**MCD**) and Logical Data Model (**MLD**) to a Physical Data Model (**MPD**) implemented via Fluent migrations[cite: 1, 2, 5].

## Getting Started & Tutorial

0. **Backend Setup & Database Seeding:** Start the Vapor backend and run the Fluent migrations (`swift run App migrate`) to initialize the MySQL schema, then populate the database using the seed data provided in the `docs/` folder before launching the server (`swift run`).
1. **Launch & Sign Up:** Open the app to view the brand logo and entrance animation, which transitions to the login screen. If you don't have an account yet, tap **Register** to create a new user profile.
2. **Onboarding & Pulse Screen:** Once logged in, you'll land on the **Pulse** screen alongside an optional onboarding guide. Feel free to follow the walkthrough or explore the app at your own pace.
3. **Log Your Data:** To get the full experience, log at least **1 meal**, **1 physical activity**, and **1 goal**. Adding more entries across different dates unlocks richer feedback—including our signature **Zen Grade**[cite: 1, 2, 5].
4. **Track & Achieve:** Keep adding meals, activities, and goals across multiple days, and watch for notifications as you complete your milestones!

## Feedback & Bug Reports

If you're feeling generous, please try to break the app! Feel free to open an issue with a bug report or share any suggestions for improvement.