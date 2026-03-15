/*
 StreakGoalView.swift
 Pantalla de selección de meta de streak en el onboarding de Yoga Fire.
 Permite al usuario elegir su meta de días de streak.
*/

import SwiftUI
import SwiftData

// MARK: - StreakGoalView

/// Pantalla de onboarding para elegir la meta de streak.
struct StreakGoalView: View {

    @Binding var hasCompletedOnboarding: Bool

    @Query private var streaks: [UserStreak]
    @Environment(\.modelContext) private var modelContext

    @State private var selectedGoal: StreakGoalOption? = nil
    @State private var showNotificationScreen = false
    @State private var appeared = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            // ScrollView garantiza accesibilidad en iPad y iPhone pequeños
            ScrollView {
                // Contenedor centrado con ancho máximo para iPad
                VStack(spacing: 28) {

                    // MARK: - Título
                    VStack(spacing: 12) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.orange, .red],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .opacity(appeared ? 1 : 0)
                            .scaleEffect(appeared ? 1 : 0.5)
                            .animation(.spring(response: 0.6, dampingFraction: 0.6), value: appeared)

                        Text("Choose your streak goal!")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1), value: appeared)
                    }
                    .padding(.horizontal, 32)

                    // MARK: - Opciones de Meta
                    VStack(spacing: 12) {
                        ForEach(Array(StreakGoalOption.allOptions.enumerated()), id: \.element.id) { index, option in
                            StreakGoalOptionCard(
                                option: option,
                                isSelected: selectedGoal?.id == option.id
                            ) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedGoal = option
                                    HapticsManager.goalSelected()
                                }
                            }
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(
                                .spring(response: 0.5, dampingFraction: 0.8)
                                .delay(0.2 + Double(index) * 0.08),
                                value: appeared
                            )
                        }
                    }

                    // MARK: - Tip
                    Text("Tip: Streak goals help you stay committed. You're 3.7x more likely to use Yoga Fire if you have an active streak!")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .opacity(appeared ? 1 : 0)
                        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.6), value: appeared)

                    // MARK: - Botones
                    VStack(spacing: 12) {
                        // COMMIT TO MY GOAL
                        Button {
                            commitToGoal()
                        } label: {
                            Text("COMMIT TO MY GOAL")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(selectedGoal != nil ? Color.yogaAccent : Color.yogaAccent.opacity(0.5))
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .disabled(selectedGoal == nil)

                        // SKIP
                        Button {
                            skipOnboarding()
                        } label: {
                            Text("SKIP")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.bottom, 8)
                    }
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.7), value: appeared)
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                .padding(.bottom, 40)
                // Ancho máximo para iPad: centrado con máximo de 540pt
                .frame(maxWidth: 540)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .onAppear { appeared = true }
        .sheet(isPresented: $showNotificationScreen) {
            NotificationPermissionView(hasCompletedOnboarding: $hasCompletedOnboarding)
                .presentationDetents([.medium, .large])
        }
    }

    // MARK: - Acciones

    private func commitToGoal() {
        HapticsManager.buttonTap()

        if let goal = selectedGoal {
            // Guardar la meta en el streak del usuario
            if let streak = streaks.first {
                streak.streakGoal = goal.days
            }
        }

        showNotificationScreen = true
    }

    private func skipOnboarding() {
        withAnimation {
            hasCompletedOnboarding = true
        }
    }
}

// MARK: - StreakGoalOptionCard

/// Card de opción de meta de streak.
struct StreakGoalOptionCard: View {

    let option: StreakGoalOption
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Indicador de color
                Circle()
                    .fill(option.color)
                    .frame(width: 12, height: 12)

                // Texto
                VStack(alignment: .leading, spacing: 2) {
                    Text(option.label)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)

                    Text(option.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // Checkmark si está seleccionado
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Color.yogaAccent : Color.secondary)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
            }
            .padding(18)
            .background(
                isSelected
                ? Color.yogaAccent.opacity(0.15)
                : Color.yogaCardBackground
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? Color.yogaAccent : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - NotificationPermissionView

/// Vista de solicitud de permisos de notificación.
struct NotificationPermissionView: View {

    @Binding var hasCompletedOnboarding: Bool
    @State private var appeared = false

    var body: some View {
        ScrollView {
            // Contenedor centrado con ancho máximo para iPad
            VStack(spacing: 28) {

                Spacer(minLength: 60)

                // Ícono
                ZStack {
                    Circle()
                        .fill(Color.yogaAccent.opacity(0.15))
                        .frame(width: 100, height: 100)

                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(Color.yogaAccent)
                }
                .opacity(appeared ? 1 : 0)
                .scaleEffect(appeared ? 1 : 0.5)
                .animation(.spring(response: 0.6, dampingFraction: 0.6), value: appeared)

                VStack(spacing: 8) {
                    Text("Protect your streak!")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)

                    Text("Turn on notifications to make sure you don't lose your streak.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)
                .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1), value: appeared)

                Spacer(minLength: 40)

                VStack(spacing: 12) {
                    // Continue to the system permission prompt
                    Button {
                        requestNotificationPermission()
                    } label: {
                        Text("Continue")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.yogaAccent)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    // SKIP
                    Button {
                        completeOnboarding()
                    } label: {
                        Text("SKIP")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.bottom, 40)
                .opacity(appeared ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.2), value: appeared)
            }
            .padding(.horizontal, 20)
            // Ancho máximo para iPad: centrado con máximo de 540pt
            .frame(maxWidth: 540)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.yogaBackground)
        .onAppear { appeared = true }
    }

    private func requestNotificationPermission() {
        HapticsManager.buttonTap()
        Task {
            await NotificationService.shared.requestAuthorization()
            await NotificationService.shared.scheduleStreakReminder()
            await MainActor.run { completeOnboarding() }
        }
    }

    private func completeOnboarding() {
        withAnimation {
            hasCompletedOnboarding = true
        }
    }
}

#Preview {
    StreakGoalView(hasCompletedOnboarding: .constant(false))
        .modelContainer(for: [UserStreak.self])
        .preferredColorScheme(.dark)
}
