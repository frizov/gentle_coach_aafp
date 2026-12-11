//
//  AddActivitySheet.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import SwiftUI

struct AddActivitySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(UserStore.self) private var userStore
    @Environment(PhysicalActivityRepository.self) private var activityRepository
    @Environment(MoveViewModel.self) private var viewModel

    @State private var name: String = ""
    @State private var selectedCategoryID: UUID?
    @State private var selectedSubcategoryID: UUID?
    @State private var date: Date = .now
    @State private var durationMinutes: Int = 30

    private let categoryColumns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    private var availableSubcategories: [PhysicalActivitySubcategoryResponseDTO] {
        viewModel.subcategories(for: selectedCategoryID)
    }

    private var selectedSubcategory: PhysicalActivitySubcategoryResponseDTO? {
        guard let selectedSubcategoryID else { return nil }
        return viewModel.subcategoryByID[selectedSubcategoryID]
    }

    private var estimatedCalories: Int {
        viewModel.calculateCalories(for: selectedSubcategoryID, durationMinutes: durationMinutes)
    }

    private var isFormValid: Bool {
        !viewModel.isSaving &&
        selectedSubcategoryID != nil &&
        name.trimmingCharacters(in: .whitespaces).count >= 2
    }

    var body: some View {
        VStack(spacing: 0) {
            // Custom Header Bar (avoids ToolbarItem double-glass wrapping)
            HStack(spacing: 12) {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 5) {
//                        Image(systemName: "xmark")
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

                Text("Log Activity")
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
                    if !viewModel.categories.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Category")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.primaryText.opacity(0.7))

                            LazyVGrid(columns: categoryColumns, spacing: 10) {
                                ForEach(viewModel.categories) { category in
                                    let isSelected = selectedCategoryID == category.id

                                    Button {
                                        withAnimation(.easeInOut(duration: 0.18)) {
                                            selectedCategoryID = category.id
                                        }
                                    } label: {
                                        Text(category.name)
                                            .font(.subheadline.weight(isSelected ? .semibold : .medium))
                                            .foregroundStyle(isSelected ? Color.accentSaffron : Color.primaryText.opacity(0.88))
                                            .multilineTextAlignment(.center)
                                            .lineLimit(2)
                                            .minimumScaleFactor(0.85)
                                            .frame(maxWidth: .infinity, minHeight: 44)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 8)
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
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Activity Type")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.primaryText.opacity(0.7))

                        Picker("Activity Type", selection: $selectedSubcategoryID) {
                            ForEach(availableSubcategories) { sub in
                                Text("\(sub.name) (Zen \(sub.zenGrade))").tag(Optional(sub.id))
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(Color.accentSaffron)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .glassEffect(.regular, in: .rect(cornerRadius: 14))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Session Name")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.primaryText.opacity(0.7))

                        TextField("e.g. Evening Walk", text: $name)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .glassEffect(.regular, in: .rect(cornerRadius: 14))
                    }

                    DatePicker("When", selection: $date)
                        .tint(Color.accentSaffron)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .glassEffect(.regular, in: .rect(cornerRadius: 14))

                    Stepper(value: $durationMinutes, in: 1...600, step: 5) {
                        HStack {
                            Text("Duration")
                            Spacer()
                            Text("\(durationMinutes) min")
                                .foregroundStyle(Color.accentSaffron)
                                .fontWeight(.semibold)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .glassEffect(.regular, in: .rect(cornerRadius: 14))

                    HStack {
                        Label("Estimated Burn", systemImage: "flame.fill")
                            .foregroundStyle(Color.primaryText.opacity(0.85))
                        Spacer()
                        Text("\(estimatedCalories) kcal")
                            .font(.headline)
                            .foregroundStyle(Color.accentSaffron)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .glassEffect(.regular, in: .rect(cornerRadius: 14))
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
        }
        .bhutaneseOcherBackground()
        .onAppear {
            let firstCategory = viewModel.categories.first
            selectedCategoryID = firstCategory?.id
            let firstSub = viewModel.subcategories(for: firstCategory?.id).first
            selectedSubcategoryID = firstSub?.id
            if let firstSub {
                name = firstSub.name
            }
        }
        .onChange(of: selectedCategoryID) { _, newCatID in
            let subs = viewModel.subcategories(for: newCatID)
            if !subs.contains(where: { $0.id == selectedSubcategoryID }) {
                selectedSubcategoryID = subs.first?.id
            }
        }
        .onChange(of: selectedSubcategoryID) { _, _ in
            if let sub = selectedSubcategory,
               name.isEmpty || viewModel.subcategories.contains(where: { $0.name == name }) {
                name = sub.name
            }
        }
    }

    private func save() async {
        guard let subID = selectedSubcategoryID else { return }
        let success = await viewModel.logActivity(
            name: name,
            date: date,
            durationMinutes: durationMinutes,
            subcategoryID: subID,
            token: userStore.token,
            repository: activityRepository
        )
        if success {
            dismiss()
        }
    }
}

#Preview {
    AddActivitySheet()
        .environment(UserStore())
        .environment(PhysicalActivityRepository())
        .environment(MoveViewModel())
        .preferredColorScheme(.dark)
}
