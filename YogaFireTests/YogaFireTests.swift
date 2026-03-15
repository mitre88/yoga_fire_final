/*
 YogaFireTests.swift
 Tests unitarios para los modelos y servicios de Yoga Fire.
*/

import Testing
import Foundation
@testable import YogaFire

// MARK: - RoutineDataProvider Tests

@Suite("Routine Data Provider")
struct RoutineDataProviderTests {

    @Test("Todas las rutinas tienen ejercicios")
    func allRoutinesHaveExercises() {
        for routine in RoutineDataProvider.allRoutines {
            #expect(!routine.exercises.isEmpty, "La rutina \(routine.name) no tiene ejercicios")
        }
    }

    @Test("La duración total es correcta")
    func totalDurationIsCorrect() {
        let wakeUp = RoutineDataProvider.wakeUp
        let expectedDuration = wakeUp.exercises.reduce(0) { $0 + $1.duration }
        #expect(wakeUp.totalDurationSeconds == expectedDuration)
    }

    @Test("La rutina Wake Up tiene 8 ejercicios")
    func wakeUpHasEightExercises() {
        #expect(RoutineDataProvider.wakeUp.exercises.count == 8)
    }

    @Test("Hay al menos 6 rutinas disponibles")
    func minimumRoutineCount() {
        #expect(RoutineDataProvider.allRoutines.count >= 6)
    }

    @Test("Todos los IDs de rutinas son únicos")
    func routineIdsAreUnique() {
        let ids = RoutineDataProvider.allRoutines.map { $0.id }
        let uniqueIds = Set(ids)
        #expect(ids.count == uniqueIds.count)
    }
}

// MARK: - UserStreak Tests

@Suite("User Streak")
struct UserStreakTests {

    @Test("El streak inicial es cero")
    func initialStreakIsZero() {
        let streak = UserStreak()
        #expect(streak.currentStreak == 0)
        #expect(streak.longestStreak == 0)
    }

    @Test("El bendómetro incrementa al completar una rutina")
    func bendомeterIncreasesOnCompletion() {
        let streak = UserStreak()
        let initialBendometer = streak.bendometer
        streak.recordCompletion(minutes: 5)
        #expect(streak.bendometer > initialBendometer)
    }

    @Test("El streak activo empieza en 1 tras la primera compleción")
    func firstCompletionStartsStreak() {
        let streak = UserStreak()
        streak.recordCompletion(minutes: 5)
        #expect(streak.currentStreak == 1)
    }

    @Test("El bendómetro no supera el 100%")
    func bendомeterCapsAt100() {
        let streak = UserStreak()
        // Completar muchas veces para intentar superar 100%
        for _ in 0..<60 {
            streak.recordCompletion(minutes: 5)
        }
        #expect(streak.bendometer <= 100.0)
    }
}

// MARK: - Exercise Tests

@Suite("Exercise")
struct ExerciseTests {

    @Test("La duración formateada es correcta para 30 segundos")
    func formattedDuration30Seconds() {
        let exercise = Exercise(
            name: "Test",
            duration: 30,
            description: "Test",
            symbolName: "figure.yoga",
            accentColor: .blue
        )
        #expect(exercise.formattedDuration == "0:30")
    }

    @Test("La duración formateada es correcta para 60 segundos")
    func formattedDuration60Seconds() {
        let exercise = Exercise(
            name: "Test",
            duration: 60,
            description: "Test",
            symbolName: "figure.yoga",
            accentColor: .blue
        )
        #expect(exercise.formattedDuration == "1:00")
    }
}
