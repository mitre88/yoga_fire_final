/*
 SettingsView.swift
 Vista de configuración de Yoga Fire.
 Permite al usuario configurar notificaciones, meta de streak y más.
*/

import SwiftUI
import SwiftData

// MARK: - SettingsView

/// Vista de configuración con opciones de notificaciones y preferencias.
struct SettingsView: View {

    @Query private var streaks: [UserStreak]
    @Environment(\.modelContext) private var modelContext

    @State private var notificationsEnabled = false
    @State private var showStreakGoalPicker = false
    @State private var appeared = false
    @AppStorage("notificationHour") private var notificationHour = 20

    private var currentStreak: UserStreak? { streaks.first }

    var body: some View {
        // Settings usa List nativo de UIKit que ya se adapta bien en iPad
        List {
            // MARK: - Streak Section
            Section {
                HStack {
                    Label("Active Streak", systemImage: "flame.fill")
                        .foregroundStyle(.primary)
                    Spacer()
                    Text("\(currentStreak?.currentStreak ?? 0) days")
                        .foregroundStyle(.secondary)
                        .fontWeight(.medium)
                }

                Button {
                    showStreakGoalPicker = true
                } label: {
                    HStack {
                        Label("Streak Goal", systemImage: "flag.fill")
                            .foregroundStyle(.primary)
                        Spacer()
                        Text("\(currentStreak?.streakGoal ?? 7) days")
                            .foregroundStyle(.secondary)
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
                .buttonStyle(.plain)

            } header: {
                Text("Streak")
            }

            // MARK: - Notifications Section
            Section {
                Toggle(isOn: $notificationsEnabled) {
                    Label("Daily Reminder", systemImage: "bell.fill")
                }
                .onChange(of: notificationsEnabled) { _, enabled in
                    if enabled {
                        Task {
                            let granted = await NotificationService.shared.requestAuthorization()
                            if granted {
                                await NotificationService.shared.scheduleStreakReminder(hour: notificationHour)
                            } else {
                                await MainActor.run { notificationsEnabled = false }
                            }
                        }
                    } else {
                        Task {
                            await NotificationService.shared.cancelAllStreakReminders()
                        }
                    }
                }

                if notificationsEnabled {
                    HStack {
                        Label("Reminder Time", systemImage: "clock")
                        Spacer()
                        Text(reminderTimeLabel)
                            .foregroundStyle(.secondary)
                    }
                }

            } header: {
                Text("Notifications")
            }

            // MARK: - About Section
            Section {
                HStack {
                    Label("Version", systemImage: "info.circle")
                    Spacer()
                    Text(appVersionLabel)
                        .foregroundStyle(.secondary)
                }

                Link(destination: URL(string: "https://yogafire.app/privacy")!) {
                    Label("Privacy Policy", systemImage: "hand.raised.fill")
                }

                Link(destination: URL(string: "https://yogafire.app/terms")!) {
                    Label("Terms of Service", systemImage: "doc.text.fill")
                }

            } header: {
                Text("About")
            }

            // MARK: - Reset Data (debug)
            #if DEBUG
            Section {
                Button(role: .destructive) {
                    resetData()
                } label: {
                    Label("Reset All Data", systemImage: "trash.fill")
                }
            } header: {
                Text("Developer")
            }
            #endif
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            appeared = true
            checkNotificationStatus()
        }
        .sheet(isPresented: $showStreakGoalPicker) {
            StreakGoalPickerSheet(currentStreak: currentStreak)
                .presentationDetents([.medium])
        }
    }

    // MARK: - Helpers

    private var reminderTimeLabel: String {
        let hour = notificationHour
        if hour < 12 {
            return "\(hour == 0 ? 12 : hour):00 AM"
        } else if hour == 12 {
            return "12:00 PM"
        } else {
            return "\(hour - 12):00 PM"
        }
    }

    private var appVersionLabel: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    private func checkNotificationStatus() {
        Task {
            let authorized = await NotificationService.shared.isAuthorized()
            await MainActor.run { notificationsEnabled = authorized }
        }
    }

    private func resetData() {
        // Eliminar todos los datos persistidos (solo debug)
        if let streak = currentStreak {
            modelContext.delete(streak)
            let newStreak = UserStreak()
            modelContext.insert(newStreak)
        }
        HapticsManager.notification(.warning)
    }
}

// MARK: - StreakGoalPickerSheet

/// Sheet para cambiar la meta de streak.
struct StreakGoalPickerSheet: View {

    let currentStreak: UserStreak?
    @Environment(\.dismiss) private var dismiss
    @State private var selectedGoal: StreakGoalOption?

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                ForEach(StreakGoalOption.allOptions) { option in
                    StreakGoalOptionCard(
                        option: option,
                        isSelected: selectedGoal?.id == option.id ||
                            (selectedGoal == nil && option.days == currentStreak?.streakGoal)
                    ) {
                        selectedGoal = option
                    }
                }
            }
            .padding(20)
            .navigationTitle("Change Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let goal = selectedGoal {
                            currentStreak?.streakGoal = goal.days
                        }
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .modelContainer(for: [
        FavoriteRoutine.self,
        CompletedRoutine.self,
        UserStreak.self
    ])
    .preferredColorScheme(.dark)
}
