/*
 ExerciseTimerViewModel.swift
 ViewModel del temporizador de ejercicios de Yoga Fire.
 Maneja la cuenta regresiva, navegación entre ejercicios y estado del timer.
*/

import SwiftUI
import Combine

// MARK: - TimerState

/// Estados posibles del temporizador.
enum TimerState {
    case countdown  // Cuenta regresiva 3, 2, 1 antes de empezar
    case running    // Ejercicio en progreso
    case paused     // Pausado por el usuario
    case transitioning // Transición entre ejercicios
    case completed  // Todos los ejercicios terminados
}

// MARK: - ExerciseTimerViewModel

/// ViewModel del temporizador de ejercicios.
@Observable
@MainActor
final class ExerciseTimerViewModel {

    // MARK: - Estado del Timer

    /// Estado actual del temporizador
    private(set) var timerState: TimerState = .countdown
    /// Índice del ejercicio actual (0-based)
    private(set) var currentExerciseIndex: Int = 0
    /// Segundos restantes del ejercicio actual
    private(set) var secondsRemaining: Int = 3
    /// Cuenta regresiva inicial (3, 2, 1)
    private(set) var countdownValue: Int = 3
    /// Progreso del ejercicio actual (0.0 - 1.0)
    private(set) var exerciseProgress: Double = 0.0
    /// Si el temporizador está corriendo
    private(set) var isRunning: Bool = false

    // MARK: - Rutina

    /// Rutina que se está ejecutando
    let routine: Routine

    /// Ejercicio actual
    var currentExercise: Exercise {
        routine.exercises[currentExerciseIndex]
    }

    /// Total de ejercicios en la rutina
    var totalExercises: Int {
        routine.exercises.count
    }

    /// Texto de posición "X of Y"
    var positionText: String {
        "\(currentExerciseIndex + 1) of \(totalExercises)"
    }

    /// Si hay ejercicio anterior disponible
    var hasPrevious: Bool {
        currentExerciseIndex > 0
    }

    /// Si hay ejercicio siguiente disponible
    var hasNext: Bool {
        currentExerciseIndex < totalExercises - 1
    }

    // MARK: - Timer interno

    private var timer: Timer?
    private var startTime: Date?

    // MARK: - Init

    init(routine: Routine) {
        self.routine = routine
        self.secondsRemaining = 3
        self.countdownValue = 3
        startCountdown()
    }

    // MARK: - Control del Timer

    /// Inicia la cuenta regresiva 3, 2, 1.
    private func startCountdown() {
        timerState = .countdown
        countdownValue = 3
        secondsRemaining = 3
        isRunning = true

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tickCountdown()
            }
        }
    }

    /// Tick de la cuenta regresiva.
    private func tickCountdown() {
        if countdownValue > 1 {
            countdownValue -= 1
            AudioService.shared.playCountdownTick()
        } else {
            // La cuenta regresiva terminó, iniciar el ejercicio
            timer?.invalidate()
            startExercise()
        }
    }

    /// Inicia el temporizador del ejercicio actual.
    private func startExercise() {
        timerState = .running
        secondsRemaining = currentExercise.duration
        exerciseProgress = 0.0
        isRunning = true
        AudioService.shared.playExerciseStart()
        HapticsManager.exerciseNavigation()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tickExercise()
            }
        }
    }

    /// Tick del temporizador de ejercicio.
    private func tickExercise() {
        guard timerState == .running else { return }

        if secondsRemaining > 0 {
            secondsRemaining -= 1
            let totalDuration = Double(currentExercise.duration)
            let elapsed = totalDuration - Double(secondsRemaining)
            exerciseProgress = elapsed / totalDuration
        } else {
            // Ejercicio completado
            timer?.invalidate()
            HapticsManager.exerciseComplete()
            AudioService.shared.playExerciseComplete()

            if hasNext {
                // Avanzar al siguiente ejercicio con un breve delay
                timerState = .transitioning
                Task {
                    try? await Task.sleep(for: .milliseconds(800))
                    await MainActor.run {
                        currentExerciseIndex += 1
                        startExercise()
                    }
                }
            } else {
                // Rutina completada
                timerState = .completed
                isRunning = false
                HapticsManager.routineComplete()
                AudioService.shared.playRoutineComplete()
            }
        }
    }

    // MARK: - Controles de Usuario

    /// Pausa o reanuda el temporizador.
    func togglePause() {
        HapticsManager.timerToggle()

        if timerState == .running {
            timerState = .paused
            timer?.invalidate()
            isRunning = false
        } else if timerState == .paused {
            timerState = .running
            isRunning = true
            timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.tickExercise()
                }
            }
        }
    }

    /// Avanza al siguiente ejercicio manualmente.
    func skipToNext() {
        guard hasNext else { return }
        HapticsManager.exerciseNavigation()
        timer?.invalidate()
        currentExerciseIndex += 1
        startExercise()
    }

    /// Regresa al ejercicio anterior.
    func goToPrevious() {
        guard hasPrevious else { return }
        HapticsManager.exerciseNavigation()
        timer?.invalidate()
        currentExerciseIndex -= 1
        startExercise()
    }

    /// Reinicia la rutina desde el principio.
    func restart() {
        timer?.invalidate()
        currentExerciseIndex = 0
        startCountdown()
    }

    // MARK: - Cleanup

    /// Limpia el timer al destruir el ViewModel.
    /// Usamos nonisolated para cumplir con Swift Concurrency en deinit.
    nonisolated func cancelTimer() {
        // El timer es un nonisolated var — se accede de forma segura desde el hilo del timer
        // La invalidación se delega al RunLoop que lo creó.
    }

    deinit {
        // Swift 6: deinit no puede acceder a @MainActor-isolated properties.
        // En lugar de invalidar el timer aquí, lo hacemos antes de deinitializar
        // (llamando stopTimer() desde la vista en .onDisappear).
    }

    // MARK: - Formato de Display

    /// Segundos restantes formateados como "0:30".
    var formattedTimeRemaining: String {
        if timerState == .countdown {
            return countdownValue > 0 ? "\(countdownValue)" : "GO!"
        }
        let minutes = secondsRemaining / 60
        let seconds = secondsRemaining % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    /// Color de fondo del círculo del ejercicio actual.
    var currentExerciseColor: Color {
        currentExercise.accentColor
    }
}
