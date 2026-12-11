//
//  AddMealSheet.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import SwiftUI

struct AddMealSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(UserStore.self) private var userStore
    @Environment(NutritionRepository.self) private var nutritionRepository
    @Environment(EatViewModel.self) private var viewModel

    @State private var selectedMealType: MealTypeOption = .lunch
    @State private var mealName: String = ""
    @State private var date: Date = .now

    // Catalog Food Picker State
    @State private var selectedFoodGroupID: UUID? = nil
    @State private var selectedFoodID: UUID? = nil
    @State private var useUnits: Bool = true
    @State private var quantityInUnits: Int = 1
    @State private var quantityInGrams: Int = 100

    // Added Foods List
    @State private var draftItems: [DraftMealFoodItem] = []

    // Optional Inline Custom Food Creation
    @State private var isCreatingCustomFood = false
    @State private var customName = ""
    @State private var customHealthGrade = 4
    @State private var customUnitName = "serving"
    @State private var customUnitGrams = 100
    @State private var customCalories = 150
    @State private var customProteins = 10
    @State private var customFats = 5
    @State private var customSugars = 4
    @State private var customGroupID: UUID? = nil

    private let mealTypeColumns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    private var availableFoods: [FoodResponseDTO] {
        viewModel.foods(in: selectedFoodGroupID)
    }

    private var selectedFood: FoodResponseDTO? {
        guard let selectedFoodID else { return nil }
        return viewModel.foodByID[selectedFoodID]
    }

    private var totals: (calories: Int, proteins: Int, fats: Int, sugars: Int, healthGrade: Int?) {
        viewModel.draftTotals(for: draftItems)
    }

    private var isFormValid: Bool {
        !viewModel.isSaving && !draftItems.isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            // Custom Header Bar (avoids ToolbarItem double-glass wrapping)
            HStack(spacing: 12) {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "xmark")
                        Text("Cancel")
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.primaryText)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .glassEffect(.regular.tint(.accentLavender), in: .capsule)
                }
                .buttonStyle(.plain)

                Spacer()

                Text("Log Meal")
                    .font(.headline)
                    .foregroundStyle(Color.primaryText)

                Spacer()

                Button {
                    Task { await save() }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "plus")
                        Text(viewModel.isSaving ? "Saving..." : "Log")
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.primaryText.opacity(isFormValid ? 1.0 : 0.45))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .glassEffect(.regular.tint(.accentSaffron), in: .capsule)
                }
                .buttonStyle(.plain)
                .disabled(!isFormValid)
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 12)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    // 2x2 Meal Type Grid
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Meal Type")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.primaryText.opacity(0.7))

                        LazyVGrid(columns: mealTypeColumns, spacing: 10) {
                            ForEach(MealTypeOption.allCases) { type in
                                let isSelected = selectedMealType == type
                                Button {
                                    withAnimation(.easeInOut(duration: 0.18)) {
                                        selectedMealType = type
                                    }
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: type.icon)
                                            .font(.caption)
                                        Text(type.rawValue)
                                            .font(.subheadline.weight(isSelected ? .semibold : .medium))
                                    }
                                    .foregroundStyle(isSelected ? Color.accentSaffron : Color.primaryText.opacity(0.88))
                                    .frame(maxWidth: .infinity, minHeight: 42)
                                    .glassEffect(.regular, in: .rect(cornerRadius: 14))
                                    .overlay {
                                        if isSelected {
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .stroke(Color.accentSaffron.opacity(0.85), lineWidth: 1.2)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Meal Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Meal Name (Optional)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.primaryText.opacity(0.7))

                        TextField("e.g. Warm Oat Bowl", text: $mealName)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .glassEffect(.regular, in: .rect(cornerRadius: 14))
                    }

                    // Date Picker
                    DatePicker("When", selection: $date)
                        .tint(Color.accentSaffron)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .glassEffect(.regular, in: .rect(cornerRadius: 14))

                    // Add Foods Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Add Ingredients")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.primaryText.opacity(0.7))

                            Spacer()

                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    isCreatingCustomFood.toggle()
                                }
                            } label: {
                                Text(isCreatingCustomFood ? "Pick Existing" : "+ Custom Food")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Color.accentSaffron)
                            }
                            .buttonStyle(.plain)
                        }

                        if isCreatingCustomFood {
                            customFoodBuilderCard
                        } else {
                            catalogFoodPickerCard
                        }
                    }

                    // Draft Items List
                    if !draftItems.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Items in Meal (\(draftItems.count))")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.primaryText.opacity(0.7))

                            ForEach(draftItems) { item in
                                HStack(spacing: 10) {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(item.displayName)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(Color.primaryText)

                                        Text(
                                            item.useUnits
                                            ? "\(item.quantityInUnits) \(item.countingUnitName) (\(item.resolvedGrams)g) • \(item.estimatedCalories) kcal"
                                            : "\(item.resolvedGrams)g • \(item.estimatedCalories) kcal"
                                        )
                                        .font(.caption)
                                        .foregroundStyle(Color.primaryText.opacity(0.65))
                                    }

                                    Spacer()

                                    Button {
                                        withAnimation(.easeInOut(duration: 0.18)) {
                                            draftItems.removeAll { $0.id == item.id }
                                        }
                                    } label: {
                                        Image(systemName: "trash")
                                            .font(.caption)
                                            .foregroundStyle(Color.accentTerracotta)
                                            .padding(8)
                                            .glassEffect(.regular, in: .circle)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(12)
                                .glassEffect(.regular, in: .rect(cornerRadius: 14))
                            }
                        }
                    }

                    // Live Nutrition Preview Card
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Label("Estimated Nourishment", systemImage: "flame.fill")
                                .foregroundStyle(Color.primaryText.opacity(0.85))
                            Spacer()
                            Text("\(totals.calories) kcal")
                                .font(.headline)
                                .foregroundStyle(Color.accentSaffron)
                        }

                        HStack {
                            Text("Protein: \(totals.proteins)g")
                            Spacer()
                            Text("Fats: \(totals.fats)g")
                            Spacer()
                            Text("Sugars: \(totals.sugars)g")
                            if let grade = totals.healthGrade {
                                Spacer()
                                Text("Grade: \(grade)/5")
                                    .foregroundStyle(Color.accentSaffron)
                            }
                        }
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color.primaryText.opacity(0.75))
                    }
                    .padding(14)
                    .glassEffect(.regular, in: .rect(cornerRadius: 14))
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
        }
        .bhutaneseOcherBackground()
        .onAppear {
            customGroupID = viewModel.foodGroups.first?.id
            selectedFoodID = availableFoods.first?.id
            if let food = selectedFood {
                quantityInGrams = food.countingUnitInG
            }
        }
        .onChange(of: selectedFoodGroupID) { _, _ in
            if !availableFoods.contains(where: { $0.id == selectedFoodID }) {
                selectedFoodID = availableFoods.first?.id
            }
        }
        .onChange(of: selectedFoodID) { _, _ in
            if let food = selectedFood {
                quantityInUnits = 1
                quantityInGrams = food.countingUnitInG
            }
        }
    }

    // MARK: - Existing Food Picker Card

    private var catalogFoodPickerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !viewModel.foodGroups.isEmpty {
                Picker("Food Group", selection: $selectedFoodGroupID) {
                    Text("All Groups").tag(Optional<UUID>.none)
                    ForEach(viewModel.foodGroups) { group in
                        Text(group.name).tag(Optional(group.id))
                    }
                }
                .pickerStyle(.menu)
                .tint(Color.accentSaffron)
            }

            Picker("Food", selection: $selectedFoodID) {
                ForEach(availableFoods) { food in
                    Text("\(food.name) (\(food.caloriesPer100g) kcal/100g)").tag(Optional(food.id))
                }
            }
            .pickerStyle(.menu)
            .tint(Color.accentSaffron)

            Picker("Measure By", selection: $useUnits) {
                Text(selectedFood?.countingUnitName.capitalized ?? "Units").tag(true)
                Text("Grams (g)").tag(false)
            }
            .pickerStyle(.segmented)

            if useUnits {
                Stepper(value: $quantityInUnits, in: 1...50) {
                    HStack {
                        Text("Quantity")
                        Spacer()
                        Text("\(quantityInUnits) \(selectedFood?.countingUnitName ?? "unit")")
                            .foregroundStyle(Color.accentSaffron)
                            .fontWeight(.semibold)
                    }
                }
            } else {
                Stepper(value: $quantityInGrams, in: 5...2000, step: 10) {
                    HStack {
                        Text("Weight")
                        Spacer()
                        Text("\(quantityInGrams) g")
                            .foregroundStyle(Color.accentSaffron)
                            .fontWeight(.semibold)
                    }
                }
            }

            Button {
                guard let food = selectedFood else { return }
                let item = DraftMealFoodItem(
                    existingFood: food,
                    customFood: nil,
                    useUnits: useUnits,
                    quantityInUnits: quantityInUnits,
                    quantityInGrams: quantityInGrams
                )
                withAnimation(.easeInOut(duration: 0.18)) {
                    draftItems.append(item)
                }
            } label: {
                HStack {
                    Spacer()
                    Image(systemName: "plus.circle.fill")
                    Text("Add to Meal")
                    Spacer()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.accentSaffron)
                .padding(.vertical, 10)
                .glassEffect(.regular, in: .capsule)
                .overlay {
                    Capsule()
                        .stroke(Color.accentSaffron.opacity(0.65), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
            .disabled(selectedFood == nil)
        }
        .padding(14)
        .glassEffect(.regular, in: .rect(cornerRadius: 16))
    }

    // MARK: - Inline Custom Food Card

    private var customFoodBuilderCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField("Food name (e.g. Homemade Dal)", text: $customName)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 10))

            if !viewModel.foodGroups.isEmpty {
                Picker("Group", selection: $customGroupID) {
                    ForEach(viewModel.foodGroups) { group in
                        Text(group.name).tag(Optional(group.id))
                    }
                }
                .pickerStyle(.menu)
                .tint(Color.accentSaffron)
            }

            HStack(spacing: 10) {
                TextField("Unit (e.g. bowl)", text: $customUnitName)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 10))

                Stepper("\(customUnitGrams)g", value: $customUnitGrams, in: 10...1000, step: 10)
            }

            Stepper("Calories / 100g: \(customCalories)", value: $customCalories, in: 0...900, step: 10)
            Stepper("Protein / 100g: \(customProteins)g", value: $customProteins, in: 0...100)
            Stepper("Fats / 100g: \(customFats)g", value: $customFats, in: 0...100)
            Stepper("Sugars / 100g: \(customSugars)g", value: $customSugars, in: 0...100)
            Stepper("Health Grade: \(customHealthGrade)/5 ★", value: $customHealthGrade, in: 1...5)

            Button {
                guard let groupID = customGroupID ?? viewModel.foodGroups.first?.id,
                      customName.trimmingCharacters(in: .whitespaces).count >= 2 else { return }

                let newFood = CreateFoodDTO(
                    name: customName.trimmingCharacters(in: .whitespaces),
                    healthGrade: customHealthGrade,
                    countingUnitName: customUnitName.isEmpty ? "serving" : customUnitName,
                    countingUnitInG: customUnitGrams,
                    proteinsPer100g: customProteins,
                    sugarsPer100g: customSugars,
                    fatsPer100g: customFats,
                    caloriesPer100g: customCalories,
                    foodGroupID: groupID
                )

                let item = DraftMealFoodItem(
                    existingFood: nil,
                    customFood: newFood,
                    useUnits: true,
                    quantityInUnits: 1,
                    quantityInGrams: customUnitGrams
                )
                withAnimation(.easeInOut(duration: 0.18)) {
                    draftItems.append(item)
                    customName = ""
                    isCreatingCustomFood = false
                }
            } label: {
                HStack {
                    Spacer()
                    Image(systemName: "plus.circle.fill")
                    Text("Create & Add to Meal")
                    Spacer()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.accentSaffron)
                .padding(.vertical, 10)
                .glassEffect(.regular, in: .capsule)
            }
            .buttonStyle(.plain)
            .disabled(customName.trimmingCharacters(in: .whitespaces).count < 2)
        }
        .padding(14)
        .glassEffect(.regular, in: .rect(cornerRadius: 16))
    }

    // MARK: - Submit

    private func save() async {
        let success = await viewModel.logMeal(
            name: mealName,
            type: selectedMealType,
            date: date,
            draftItems: draftItems,
            token: userStore.token,
            repository: nutritionRepository
        )
        if success {
            dismiss()
        }
    }
}

#Preview {
    AddMealSheet()
        .environment(UserStore())
        .environment(NutritionRepository())
        .environment(EatViewModel())
        .preferredColorScheme(.dark)
}
