//
//  TabHeaderView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import SwiftUI

struct TabHeaderView: View {
    let title: String
    var showProfileButton: Bool = true

    var body: some View {
        HStack(alignment: .center) {
            Text(title.uppercased())
                .font(.title3.weight(.medium))
                .tracking(3)
                .foregroundStyle(Color.primaryText)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .glassEffect(.regular, in: .rect(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.accentSaffron.opacity(0.85), lineWidth: 1.2)
                }

            Spacer()

            if showProfileButton {
                NavigationLink {
                    ProfileView()
                } label: {
                    Image(systemName: "person.crop.circle.badge.magnifyingglass")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(Color.accentSaffron)
                        .frame(width: 40, height: 40)
                        .glassEffect(.regular, in: .rect(cornerRadius: 11))
                        .overlay {
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .stroke(Color.accentSaffron.opacity(0.65), lineWidth: 1)
                        }
                        .frame(width: 44, height: 44, alignment: .trailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Profile")
            }
        }
    }
}

#Preview {
    NavigationStack {
        VStack {
            TabHeaderView(title: "Pulse")
            Spacer()
        }
        .padding(.horizontal, 24)
        .bhutaneseOcherBackground()
    }
    .preferredColorScheme(.dark)
}
