/*
 DashboardView.swift
 Vista del Dashboard de Yoga Fire.
 Muestra el Bendometer, estadísticas de streak e historial de rutinas.
*/

import SwiftUI
import SwiftData

// MARK: - DashboardView

/// Vista del Dashboard con estadísticas del usuario.
struct DashboardView: View {

    @State private var viewModel = DashboardViewModel()
    @State private var appeared = false

    @Query private var streaks: [UserStreak]
    @Query(sort: \CompletedRoutine.completedAt, order: .reverse) private var completedRoutines: [CompletedRoutine]

    private var currentStreak: UserStreak? { streaks.first }

    var body: some View {
        ScrollView {
            // Contenedor centrado con ancho máximo para iPad
            VStack(spacing: 20) {

                // MARK: - Tab Selector
                HStack(spacing: 0) {
                    ForEach(DashboardTab.allCases, id: \.self) { tab in
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                viewModel.selectedTab = tab
                            }
                        } label: {
                            Text(tab.rawValue)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(viewModel.selectedTab == tab ? .primary : .secondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    viewModel.selectedTab == tab
                                    ? Color.yogaElevated
                                    : Color.clear
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(4)
                .background(Color.yogaCardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 16)
                .opacity(appeared ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.05), value: appeared)

                // MARK: - Contenido por Tab
                if viewModel.selectedTab == .stats {
                    statsContent
                } else {
                    historyContent
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 32)
            // Ancho máximo para iPad: centrado
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("Dashboard")
        .navigationBarTitleDisplayMode(.large)
        .onAppear { appeared = true }
    }

    // MARK: - Stats Content

    private var statsContent: some View {
        VStack(spacing: 20) {

            // MARK: - Bendometer
            BendometerView(
                progress: viewModel.bendometerProgress(streak: currentStreak),
                label: viewModel.bendometerLabel(streak: currentStreak),
                nextDayBonus: "+2%"
            )
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)
            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.15), value: appeared)

            // MARK: - My Stats
            VStack(alignment: .leading, spacing: 12) {
                Text("MY STATS")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                    .tracking(1.5)
                    .padding(.horizontal, 16)

                HStack(spacing: 12) {
                    StatCard(
                        title: "ACTIVE STREAK",
                        value: "\(currentStreak?.currentStreak ?? 0)",
                        unit: "day",
                        symbol: "flame.fill",
                        color: .orange
                    )

                    StatCard(
                        title: "LONGEST STREAK",
                        value: "\(currentStreak?.longestStreak ?? 0)",
                        unit: "day",
                        symbol: "trophy.fill",
                        color: .yellow
                    )
                }
                .padding(.horizontal, 16)

                HStack(spacing: 12) {
                    StatCard(
                        title: "TOTAL ROUTINES",
                        value: "\(currentStreak?.totalRoutinesCompleted ?? 0)",
                        unit: "done",
                        symbol: "checkmark.circle.fill",
                        color: .yogaAccent
                    )

                    StatCard(
                        title: "TOTAL MINUTES",
                        value: "\(currentStreak?.totalMinutesStretched ?? 0)",
                        unit: "min",
                        symbol: "clock.fill",
                        color: .yogaLowerBack
                    )
                }
                .padding(.horizontal, 16)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)
            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.3), value: appeared)

            // MARK: - Streak Goal Progress
            if let streak = currentStreak {
                StreakGoalProgressCard(streak: streak)
                    .padding(.horizontal, 16)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.45), value: appeared)
            }
        }
    }

    // MARK: - History Content

    private var historyContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            if completedRoutines.isEmpty {
                ContentUnavailableView(
                    "No history yet",
                    systemImage: "clock.badge.xmark",
                    description: Text("Complete your first routine to start tracking your history.")
                )
                .padding(.top, 40)
            } else {
                ForEach(completedRoutines) { record in
                    HistoryRowView(record: record)
                        .padding(.horizontal, 16)
                }
            }
        }
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.15), value: appeared)
    }
}

// MARK: - BendometerView

/// Gauage circular del "Bendometer" que muestra el nivel de flexibilidad.
struct BendometerView: View {

    let progress: Double
    let label: String
    let nextDayBonus: String

    @State private var animatedProgress: Double = 0

    var body: some View {
        VStack(spacing: 16) {
            Text("BENDOMETER")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .tracking(1.5)

            ZStack {
                // Arco de fondo
                Circle()
                    .trim(from: 0.1, to: 0.9)
                    .stroke(Color.yogaElevated, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                    .rotationEffect(.degrees(126))
                    .frame(width: 180, height: 180)

                // Arco de progreso
                Circle()
                    .trim(from: 0.1, to: 0.1 + animatedProgress * 0.8)
                    .stroke(
                        LinearGradient(
                            colors: [.yogaAccent, Color(hex: "#5AC8FA")],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        style: StrokeStyle(lineWidth: 16, lineCap: .round)
                    )
                    .rotationEffect(.degrees(126))
                    .frame(width: 180, height: 180)
                    .animation(.spring(response: 1.2, dampingFraction: 0.8), value: animatedProgress)

                // Label central
                VStack(spacing: 2) {
                    Text(label)
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())

                    Text("Flexibility")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            // Next day bonus
            Label("Next Day: \(nextDayBonus)", systemImage: "arrow.up.circle.fill")
                .font(.caption)
                .foregroundStyle(Color.yogaAccent)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color.yogaCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal, 16)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { _, newValue in
            animatedProgress = newValue
        }
    }
}

// MARK: - StatCard

/// Card de estadística individual.
struct StatCard: View {

    let title: String
    let value: String
    let unit: String
    let symbol: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: symbol)
                    .foregroundStyle(color)
                    .font(.headline)

                Spacer()
            }

            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text(value)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())

                Text(unit)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(title)
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .tracking(1)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.yogaCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - StreakGoalProgressCard

/// Tarjeta con progreso hacia la meta de streak del usuario.
struct StreakGoalProgressCard: View {

    let streak: UserStreak

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("STREAK GOAL")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .tracking(1.5)

            HStack {
                Image(systemName: "flag.fill")
                    .foregroundStyle(Color.yogaAccent)

                Text("\(streak.streakGoal) day goal")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)

                Spacer()

                Text("\(streak.daysToGoal) days left")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // Barra de progreso
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.yogaElevated)
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [.yogaAccent, Color(hex: "#5AC8FA")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * streak.streakProgress, height: 8)
                        .animation(.spring(response: 1.0, dampingFraction: 0.8), value: streak.streakProgress)
                }
            }
            .frame(height: 8)
        }
        .padding(18)
        .background(Color.yogaCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - HistoryRowView

/// Fila de historial de rutina completada.
struct HistoryRowView: View {

    let record: CompletedRoutine

    private var formattedDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: record.completedAt, relativeTo: .now)
    }

    var body: some View {
        HStack(spacing: 14) {
            // Ícono
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.yogaAccent.opacity(0.15))
                    .frame(width: 44, height: 44)

                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Color.yogaAccent)
                    .font(.title3)
            }

            // Info
            VStack(alignment: .leading, spacing: 2) {
                Text(record.routineName)
                    .font(.headline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)

                Text("\(record.exerciseCount) exercises · \(record.durationMinutes) min")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(formattedDate)
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .background(Color.yogaCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

#Preview {
    NavigationStack {
        DashboardView()
    }
    .modelContainer(for: [
        FavoriteRoutine.self,
        CompletedRoutine.self,
        UserStreak.self,
        ExerciseRecord.self
    ])
    .preferredColorScheme(.dark)
}
