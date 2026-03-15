/*
 CompletionView.swift
 Pantalla de felicitación al completar una rutina en Yoga Fire.
 Muestra el checkmark animado, streak activo y resumen de la sesión.
*/

import SwiftUI
import SwiftData

// MARK: - CompletionView

/// Pantalla de compleción de rutina con animación de checkmark y stats.
struct CompletionView: View {

    let routine: Routine
    let onDone: () -> Void

    @Query private var streaks: [UserStreak]
    @Query(sort: \CompletedRoutine.completedAt, order: .reverse) private var completedRoutines: [CompletedRoutine]

    @State private var showCheckmark = false
    @State private var showContent = false
    @State private var showConfetti = false

    private var currentStreak: UserStreak? { streaks.first }

    var body: some View {
        ZStack {
            // Fondo negro
            Color.black.ignoresSafeArea()

            // Confetti particles
            if showConfetti {
                ConfettiView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }

            ScrollView {
                VStack(spacing: 28) {

                    Spacer(minLength: 40)

                    // MARK: - Checkmark animado
                    ZStack {
                        Circle()
                            .fill(Color.yogaCardBackground)
                            .frame(width: 120, height: 120)

                        Image(systemName: "checkmark")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundStyle(Color.yogaAccent)
                            .scaleEffect(showCheckmark ? 1.0 : 0.3)
                            .opacity(showCheckmark ? 1.0 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.5), value: showCheckmark)
                    }

                    // MARK: - Título
                    VStack(spacing: 8) {
                        Text("Congrats!")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .opacity(showContent ? 1 : 0)
                            .offset(y: showContent ? 0 : 20)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1), value: showContent)

                        Text("You completed your daily routine.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .opacity(showContent ? 1 : 0)
                            .offset(y: showContent ? 0 : 20)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.2), value: showContent)
                    }

                    // MARK: - Streak Card
                    if let streak = currentStreak {
                        StreakSummaryCard(streak: streak)
                            .opacity(showContent ? 1 : 0)
                            .offset(y: showContent ? 0 : 20)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.3), value: showContent)
                    }

                    // MARK: - Routine Summary
                    RoutineSummaryCard(routine: routine)
                        .opacity(showContent ? 1 : 0)
                        .offset(y: showContent ? 0 : 20)
                        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.4), value: showContent)

                    // MARK: - Share Button
                    ShareLink(item: shareText) {
                        Label("Share Routine", systemImage: "square.and.arrow.up")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.yogaCardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal, 16)
                    .opacity(showContent ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.5), value: showContent)

                    // MARK: - DONE Button
                    Button {
                        HapticsManager.buttonTap()
                        onDone()
                    } label: {
                        Text("DONE")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.yogaAccent)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 32)
                    .opacity(showContent ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.6), value: showContent)
                }
            }
        }
        .onAppear {
            // Secuencia de animaciones
            withAnimation {
                showCheckmark = true
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation {
                    showContent = true
                    showConfetti = true
                }
                HapticsManager.routineComplete()
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                withAnimation {
                    showConfetti = false
                }
            }
        }
    }

    private var shareText: String {
        "I just completed the \(routine.name) routine on Yoga Fire! \(routine.exercises.count) exercises in \(routine.totalMinutes) minutes."
    }

    private func shareRoutine() {
        // Handled via ShareLink
    }
}

// MARK: - StreakSummaryCard

/// Card de resumen del streak actual.
struct StreakSummaryCard: View {

    let streak: UserStreak

    // Días de la semana para el calendario
    private var weekDays: [(String, Bool)] {
        let calendar = Calendar.current
        let today = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "EE"

        return (0..<7).compactMap { offset -> (String, Bool)? in
            guard let date = calendar.date(byAdding: .day, value: -6 + offset, to: today) else {
                return nil
            }
            // Marcar como completado si está dentro del streak actual
            let daysAgo = calendar.dateComponents([.day], from: date, to: today).day ?? 0
            let isCompleted = daysAgo < streak.currentStreak
            return (String(formatter.string(from: date).prefix(2)), isCompleted)
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            // Streak count
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundStyle(.orange)
                    .font(.title2)

                Text("\(streak.currentStreak) day")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)

                Text("ACTIVE STREAK")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                    .tracking(1)
                    .padding(.top, 4)

                Spacer()
            }

            // Mini calendar de la semana
            HStack(spacing: 0) {
                ForEach(Array(weekDays.enumerated()), id: \.offset) { _, dayInfo in
                    VStack(spacing: 6) {
                        Text(dayInfo.0)
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        ZStack {
                            Circle()
                                .fill(dayInfo.1 ? Color.yogaAccent : Color.yogaElevated)
                                .frame(width: 28, height: 28)

                            if dayInfo.1 {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(.white)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }

            // Tip de streak restore
            if streak.currentStreak < 2 {
                Text("Tip: Unlock a Streak Restore by reaching a 2 day streak.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(20)
        .background(Color.yogaCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 16)
    }
}

// MARK: - RoutineSummaryCard

/// Card de resumen de la rutina completada.
struct RoutineSummaryCard: View {

    let routine: Routine

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("ROUTINE SUMMARY")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .tracking(1.5)

            HStack(spacing: 32) {
                // Ejercicios
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(routine.exercises.count)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                    Text("Exercises")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // Duración
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(routine.totalMinutes)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                    Text("Minutes")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // Área del cuerpo
                VStack(alignment: .trailing, spacing: 4) {
                    Image(systemName: routine.bodyArea.symbolName)
                        .font(.title2)
                        .foregroundStyle(routine.bodyArea.color)
                    Text(routine.bodyArea.rawValue)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(20)
        .background(Color.yogaCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 16)
    }
}

// MARK: - ConfettiView

/// Vista de confetti con partículas animadas usando Canvas.
struct ConfettiView: View {

    @State private var particles: [ConfettiParticle] = []

    private let colors: [Color] = [
        .yogaAccent, .yogaHips, .yogaNeck, .yogaShoulders, .yogaSplits, .yogaWakeUp, .yogaHamstrings
    ]

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let now = timeline.date.timeIntervalSinceReferenceDate
                for particle in particles {
                    let age = now - particle.createdAt
                    guard age < particle.lifetime else { continue }

                    let opacity = max(0, 1 - (age / particle.lifetime))
                    let x = particle.startX + sin(age * particle.frequency) * particle.amplitude
                    let y = particle.startY + age * particle.speed

                    context.opacity = opacity
                    context.fill(
                        Path(ellipseIn: CGRect(x: x, y: y, width: 8, height: 8)),
                        with: .color(particle.color)
                    )
                }
            }
        }
        .onAppear {
            // Generar partículas de confetti
            let now = Date().timeIntervalSinceReferenceDate
            let screenWidth = 400.0 // Approximate width; actual layout adapts
            particles = (0..<80).map { _ in
                ConfettiParticle(
                    startX: Double.random(in: 0...screenWidth),
                    startY: Double.random(in: -50...0),
                    speed: Double.random(in: 80...200),
                    frequency: Double.random(in: 1...4),
                    amplitude: Double.random(in: 20...60),
                    lifetime: Double.random(in: 2.5...4.0),
                    createdAt: now - Double.random(in: 0...1.5),
                    color: colors.randomElement() ?? .blue
                )
            }
        }
    }
}

/// Datos de una partícula de confetti.
struct ConfettiParticle {
    let startX, startY, speed, frequency, amplitude, lifetime, createdAt: Double
    let color: Color
}

#Preview {
    CompletionView(
        routine: RoutineDataProvider.wakeUp,
        onDone: {}
    )
    .modelContainer(for: [
        FavoriteRoutine.self,
        CompletedRoutine.self,
        UserStreak.self
    ])
    .preferredColorScheme(.dark)
}
