/*
 ExerciseTimerView.swift
 Vista del temporizador de ejercicios de Yoga Fire.
 Muestra el ejercicio actual con círculo de progreso animado y controles.
*/

import SwiftUI
import SwiftData

// MARK: - ExerciseTimerView

/// Pantalla fullscreen del temporizador de ejercicios.
struct ExerciseTimerView: View {

    let routine: Routine

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var streaks: [UserStreak]

    @State private var viewModel: ExerciseTimerViewModel
    @State private var showCompletion = false

    init(routine: Routine) {
        self.routine = routine
        self._viewModel = State(initialValue: ExerciseTimerViewModel(routine: routine))
    }

    var body: some View {
        GeometryReader { proxy in
            let circleSize = min(max(proxy.size.width * 0.56, 220), 320)
            let innerCircleSize = circleSize - 40
            let contentWidth = min(proxy.size.width - 32, 640)

            ZStack {
                // Fondo adaptativo al color del ejercicio
                Color.black
                    .ignoresSafeArea()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 0) {
                        Spacer(minLength: 28)

                        // MARK: - Círculo principal del ejercicio
                        ZStack {
                            // Anillo de progreso de fondo
                            Circle()
                                .stroke(.white.opacity(0.1), lineWidth: 8)
                                .frame(width: circleSize, height: circleSize)

                            // Anillo de progreso animado
                            Circle()
                                .trim(from: 0, to: viewModel.timerState == .countdown ? 1.0 : viewModel.exerciseProgress)
                                .stroke(
                                    viewModel.currentExerciseColor,
                                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                                )
                                .frame(width: circleSize, height: circleSize)
                                .rotationEffect(.degrees(-90))
                                .animation(.linear(duration: 1.0), value: viewModel.exerciseProgress)

                            // Círculo interior con ícono del ejercicio
                            ZStack {
                                Circle()
                                    .fill(viewModel.currentExerciseColor.opacity(0.2))
                                    .frame(width: innerCircleSize, height: innerCircleSize)

                                if viewModel.timerState == .countdown {
                                    // Cuenta regresiva 3, 2, 1
                                    VStack(spacing: 4) {
                                        Text(viewModel.countdownValue > 0 ? "\(viewModel.countdownValue)" : "GO!")
                                            .font(.system(size: 72, weight: .bold, design: .rounded))
                                            .foregroundStyle(.white)
                                            .contentTransition(.numericText(countsDown: true))
                                            .id(viewModel.countdownValue)
                                    }
                                } else {
                                    // Ícono del ejercicio
                                    VStack(spacing: 12) {
                                        Image(systemName: viewModel.currentExercise.symbolName)
                                            .font(.system(size: 56))
                                            .foregroundStyle(viewModel.currentExerciseColor)
                                            .symbolEffect(.pulse.byLayer, options: .repeating, value: viewModel.timerState == .running)
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 32)

                        // MARK: - Nombre del ejercicio
                        if viewModel.timerState != .countdown {
                            VStack(spacing: 8) {
                                Text(viewModel.currentExercise.name)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                                    .multilineTextAlignment(.center)
                                    .transition(.asymmetric(
                                        insertion: .move(edge: .trailing).combined(with: .opacity),
                                        removal: .move(edge: .leading).combined(with: .opacity)
                                    ))
                                    .id(viewModel.currentExerciseIndex)

                                Text(viewModel.currentExercise.description)
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.6))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 32)
                            }
                        }

                        // MARK: - Temporizador grande
                        Text(viewModel.formattedTimeRemaining)
                            .font(.system(size: viewModel.timerState == .countdown ? 80 : 56, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .monospacedDigit()
                            .contentTransition(.numericText(countsDown: true))
                            .padding(.top, viewModel.timerState == .countdown ? 0 : 24)
                            .animation(.easeInOut(duration: 0.3), value: viewModel.formattedTimeRemaining)

                        Spacer(minLength: 0)
                    }
                    .frame(maxWidth: contentWidth)
                    .frame(
                        minHeight: proxy.size.height - proxy.safeAreaInsets.top - proxy.safeAreaInsets.bottom,
                        alignment: .top
                    )
                    .padding(.horizontal, 16)
                    .padding(.bottom, viewModel.timerState == .countdown ? 48 : 164)
                    .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                headerBar
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 14)
                    .background(
                        LinearGradient(
                            colors: [
                                Color.black.opacity(0.95),
                                Color.black.opacity(0.72),
                                Color.black.opacity(0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if viewModel.timerState != .countdown {
                    timerControls
                        .padding(.horizontal, 24)
                        .padding(.top, 12)
                        .padding(.bottom, max(proxy.safeAreaInsets.bottom, 16))
                        .background(
                            LinearGradient(
                                colors: [
                                    Color.black.opacity(0),
                                    Color.black.opacity(0.7),
                                    Color.black.opacity(0.92)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
            }
        }
        .onChange(of: viewModel.timerState) { _, newState in
            if newState == .completed {
                // Registrar la compleción y mostrar pantalla de éxito
                recordCompletion()
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                    showCompletion = true
                }
            }
        }
        .fullScreenCover(isPresented: $showCompletion) {
            CompletionView(
                routine: routine,
                onDone: {
                    showCompletion = false
                    dismiss()
                }
            )
        }
    }

    private var headerBar: some View {
        ZStack {
            Text(viewModel.positionText)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundStyle(.white)

            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .padding(12)
                        .background(.white.opacity(0.15))
                        .clipShape(Circle())
                }

                Spacer()

                Button(action: {}) {
                    Image(systemName: "info.circle")
                        .font(.title3)
                        .foregroundStyle(.white.opacity(0.65))
                        .padding(12)
                        .background(.white.opacity(0.08))
                        .clipShape(Circle())
                }
                .disabled(true)
                .accessibilityHidden(true)
            }
        }
    }

    private var timerControls: some View {
        HStack(spacing: 40) {
            // Botón anterior
            Button {
                viewModel.goToPrevious()
            } label: {
                Image(systemName: "backward.fill")
                    .font(.title)
                    .foregroundStyle(viewModel.hasPrevious ? .white : .white.opacity(0.3))
                    .padding(20)
                    .background(.white.opacity(0.15))
                    .clipShape(Circle())
            }
            .disabled(!viewModel.hasPrevious)

            // Botón pausa/play
            Button {
                viewModel.togglePause()
            } label: {
                Image(systemName: viewModel.timerState == .paused ? "play.fill" : "pause.fill")
                    .font(.title)
                    .foregroundStyle(.white)
                    .padding(24)
                    .background(Color.yogaAccent)
                    .clipShape(Circle())
            }

            // Botón siguiente
            Button {
                viewModel.skipToNext()
            } label: {
                Image(systemName: "forward.fill")
                    .font(.title)
                    .foregroundStyle(viewModel.hasNext ? .white : .white.opacity(0.3))
                    .padding(20)
                    .background(.white.opacity(0.15))
                    .clipShape(Circle())
            }
            .disabled(!viewModel.hasNext)
        }
    }

    // MARK: - Registrar Compleción

    private func recordCompletion() {
        // Guardar en historial
        let completed = CompletedRoutine(
            routineId: routine.id,
            routineName: routine.name,
            exerciseCount: routine.exercises.count,
            durationMinutes: routine.totalMinutes
        )
        modelContext.insert(completed)

        // Actualizar el streak del usuario
        if let streak = streaks.first {
            streak.recordCompletion(minutes: routine.totalMinutes)
        }

        // Enviar notificación local (si está autorizada)
        Task {
            await NotificationService.shared.sendCompletionNotification(routineName: routine.name)
        }
    }
}

#Preview {
    ExerciseTimerView(routine: RoutineDataProvider.lowerBack1)
        .modelContainer(for: [
            FavoriteRoutine.self,
            CompletedRoutine.self,
            UserStreak.self,
            ExerciseRecord.self
        ])
        .preferredColorScheme(.dark)
}
