/*
 Routine.swift
 Modelo de datos para rutinas de stretching/yoga.
 Incluye rutinas predefinidas y persistencia de favoritos con SwiftData.
*/

import SwiftUI
import SwiftData

// MARK: - FavoriteRoutine (SwiftData - persistida)

/// Registro persistido de una rutina marcada como favorita.
@Model
final class FavoriteRoutine {
    var routineId: String
    var savedAt: Date

    init(routineId: String) {
        self.routineId = routineId
        self.savedAt = .now
    }
}

// MARK: - CompletedRoutine (SwiftData - persistida)

/// Registro persistido de una rutina completada (para historial y streaks).
@Model
final class CompletedRoutine {
    var routineId: String
    var routineName: String
    var exerciseCount: Int
    var durationMinutes: Int
    var completedAt: Date
    /// Fecha del día (sin hora) para agrupar por día
    var dayKey: String

    init(routineId: String, routineName: String, exerciseCount: Int, durationMinutes: Int) {
        self.routineId = routineId
        self.routineName = routineName
        self.exerciseCount = exerciseCount
        self.durationMinutes = durationMinutes
        self.completedAt = .now
        // Crear clave del día como "YYYY-MM-DD"
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        self.dayKey = formatter.string(from: .now)
    }
}

// MARK: - Routine (Struct - datos estáticos de contenido)

/// Datos estáticos de una rutina, definidos en código (no persistidos).
struct Routine: Identifiable, Hashable {
    let id: String
    /// Nombre de la rutina
    let name: String
    /// Área del cuerpo objetivo
    let bodyArea: BodyArea
    /// Descripción breve de la rutina
    let description: String
    /// Lista de ejercicios en orden
    let exercises: [Exercise]
    /// Dificultad visual (no funcional)
    let difficulty: RoutineDifficulty

    /// Duración total en segundos
    var totalDurationSeconds: Int {
        exercises.reduce(0) { $0 + $1.duration }
    }

    /// Duración total en minutos (redondeado hacia arriba)
    var totalMinutes: Int {
        Int(ceil(Double(totalDurationSeconds) / 60.0))
    }

    /// Texto formateado de duración ej. "5 MINUTES"
    var formattedDuration: String {
        "\(totalMinutes) MINUTES"
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: Routine, rhs: Routine) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - RoutineDifficulty

enum RoutineDifficulty: String, CaseIterable, Codable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"

    var color: Color {
        switch self {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }
}

// MARK: - RoutineDataProvider (Datos estáticos)

/// Proveedor de datos estáticos con todas las rutinas predefinidas.
enum RoutineDataProvider {

    // MARK: - Colores para ejercicios (rotación)
    private static let exerciseColors: [Color] = [
        Color(hex: "#FF6B6B"),
        Color(hex: "#4ECDC4"),
        Color(hex: "#45B7D1"),
        Color(hex: "#96CEB4"),
        Color(hex: "#FFEAA7"),
        Color(hex: "#DDA0DD"),
        Color(hex: "#FF8C42"),
        Color(hex: "#A8E6CF")
    ]

    private static let exerciseSymbols: [String] = [
        "figure.yoga",
        "figure.cooldown",
        "figure.mind.and.body",
        "figure.arms.open",
        "figure.flexibility",
        "figure.run",
        "figure.roll",
        "figure.walk"
    ]

    /// Crea un ejercicio con color e ícono asignados por índice.
    private static func makeExercise(
        name: String,
        duration: Int,
        description: String,
        index: Int
    ) -> Exercise {
        Exercise(
            name: name,
            duration: duration,
            description: description,
            symbolName: exerciseSymbols[index % exerciseSymbols.count],
            accentColor: exerciseColors[index % exerciseColors.count]
        )
    }

    // MARK: - Todas las rutinas

    /// Todas las rutinas disponibles en la app.
    static let allRoutines: [Routine] = [
        wakeUp,
        lowerBack1,
        hipsOpener,
        shouldersRelease,
        neckRelief,
        splitsPrep,
        hamstringStretch
    ]

    /// Rutinas agrupadas por área del cuerpo.
    static var routinesByArea: [BodyArea: [Routine]] {
        Dictionary(grouping: allRoutines, by: { $0.bodyArea })
    }

    // MARK: - Wake Up

    static let wakeUp = Routine(
        id: "wake_up",
        name: "Wake Up",
        bodyArea: .wakeUp,
        description: "A gentle morning routine to energize your body and wake up every muscle group.",
        exercises: [
            makeExercise(name: "Cat Cow", duration: 30, description: "Arch and round the spine in sync with breath", index: 0),
            makeExercise(name: "Downward Dog", duration: 30, description: "Lengthen the spine and stretch the hamstrings", index: 1),
            makeExercise(name: "Standing Forward Bend", duration: 45, description: "Fold forward to stretch the hamstrings and back", index: 2),
            makeExercise(name: "Mountain Pose", duration: 30, description: "Stand tall and ground through the feet", index: 3),
            makeExercise(name: "Side Stretch Left", duration: 30, description: "Reach up and over to open the left side body", index: 4),
            makeExercise(name: "Side Stretch Right", duration: 30, description: "Reach up and over to open the right side body", index: 5),
            makeExercise(name: "Neck Rolls", duration: 30, description: "Gently roll the neck to release tension", index: 6),
            makeExercise(name: "Child's Pose", duration: 45, description: "Rest and breathe into the hips and lower back", index: 7)
        ],
        difficulty: .beginner
    )

    // MARK: - Lower Back 1

    static let lowerBack1 = Routine(
        id: "lower_back_1",
        name: "Lower Back 1",
        bodyArea: .lowerBack,
        description: "A series of stretches designed to increase flexibility in the lower back.",
        exercises: [
            makeExercise(name: "Cat Cow", duration: 30, description: "Mobilize the spine with cat-cow movement", index: 0),
            makeExercise(name: "Downward Dog", duration: 30, description: "Decompress the spine and stretch the back body", index: 1),
            makeExercise(name: "Lunge", duration: 45, description: "Open the hip flexors with a low lunge", index: 2),
            makeExercise(name: "Reverse Lunge", duration: 45, description: "Step back into a reverse lunge for balance", index: 3),
            makeExercise(name: "Butterfly", duration: 30, description: "Sit tall and press knees toward the floor", index: 4),
            makeExercise(name: "Knees-to-Chest", duration: 30, description: "Hug both knees into the chest to release the back", index: 5),
            makeExercise(name: "Spinal Twist", duration: 30, description: "Rotate the spine lying on your back", index: 6),
            makeExercise(name: "Child's Pose", duration: 30, description: "Sink the hips back and breathe into the back", index: 7)
        ],
        difficulty: .beginner
    )

    // MARK: - Hips Opener

    static let hipsOpener = Routine(
        id: "hips_opener",
        name: "Hips Opener",
        bodyArea: .hips,
        description: "Deep hip opening sequence to release tension and increase mobility.",
        exercises: [
            makeExercise(name: "Butterfly", duration: 45, description: "Hold the butterfly pose and breathe into the hips", index: 0),
            makeExercise(name: "Pigeon Pose", duration: 45, description: "Deep hip external rotation stretch", index: 1),
            makeExercise(name: "Frog Pose", duration: 30, description: "Wide-knee position for inner hip release", index: 2),
            makeExercise(name: "Lizard Lunge", duration: 45, description: "Low lunge with front foot outside the hand", index: 3),
            makeExercise(name: "Happy Baby", duration: 30, description: "Rock gently side to side in happy baby pose", index: 4),
            makeExercise(name: "Hip Circles", duration: 30, description: "Circular motion to loosen the hip joints", index: 5),
            makeExercise(name: "Seated Forward Fold", duration: 30, description: "Fold over extended legs for hamstring and hip release", index: 6),
            makeExercise(name: "Figure Four", duration: 30, description: "Cross ankle over knee for piriformis stretch", index: 7)
        ],
        difficulty: .intermediate
    )

    // MARK: - Shoulders Release

    static let shouldersRelease = Routine(
        id: "shoulders_release",
        name: "Shoulders Release",
        bodyArea: .shoulders,
        description: "Release tension from the shoulders, chest, and upper back.",
        exercises: [
            makeExercise(name: "Arm Across Chest", duration: 30, description: "Pull one arm across the chest for posterior shoulder stretch", index: 0),
            makeExercise(name: "Eagle Arms", duration: 30, description: "Wrap the arms to stretch the upper back", index: 1),
            makeExercise(name: "Thread the Needle", duration: 45, description: "Slide one arm under the body to open the shoulder", index: 2),
            makeExercise(name: "Cow Face Arms", duration: 30, description: "Clasp hands behind the back for shoulder mobility", index: 3),
            makeExercise(name: "Shoulder Rolls", duration: 30, description: "Roll shoulders forward and back to warm up", index: 4),
            makeExercise(name: "Doorway Stretch", duration: 45, description: "Press forearms into a door frame to open the chest", index: 5),
            makeExercise(name: "Reverse Prayer", duration: 30, description: "Press palms together behind the back", index: 6),
            makeExercise(name: "Neck Side Bend", duration: 30, description: "Gently tilt the ear toward the shoulder", index: 7)
        ],
        difficulty: .beginner
    )

    // MARK: - Neck Relief

    static let neckRelief = Routine(
        id: "neck_relief",
        name: "Neck Relief",
        bodyArea: .neck,
        description: "Targeted stretches to relieve neck tension and headaches.",
        exercises: [
            makeExercise(name: "Neck Side Bend", duration: 30, description: "Tilt ear to shoulder and hold", index: 0),
            makeExercise(name: "Chin Tucks", duration: 30, description: "Pull chin back to strengthen deep neck flexors", index: 1),
            makeExercise(name: "Neck Rotation", duration: 30, description: "Turn head side to side through full range", index: 2),
            makeExercise(name: "Upper Trap Stretch", duration: 45, description: "Tilt head and apply gentle hand pressure", index: 3),
            makeExercise(name: "Levator Scap Stretch", duration: 45, description: "Turn head and tuck chin to stretch the levator scapulae", index: 4),
            makeExercise(name: "Scalene Stretch", duration: 30, description: "Anchor shoulder down and tilt head to stretch the scalenes", index: 5),
            makeExercise(name: "Neck Flexion", duration: 30, description: "Drop chin to chest and breathe", index: 6),
            makeExercise(name: "Neck Extension", duration: 30, description: "Gently look up to stretch the front of the neck", index: 7)
        ],
        difficulty: .beginner
    )

    // MARK: - Splits Prep

    static let splitsPrep = Routine(
        id: "splits_prep",
        name: "Splits Prep",
        bodyArea: .splits,
        description: "Progressive stretches to work toward full front splits.",
        exercises: [
            makeExercise(name: "Standing Forward Fold", duration: 45, description: "Warm up the hamstrings and hip flexors", index: 0),
            makeExercise(name: "Low Lunge", duration: 60, description: "Sink the hips low to open the hip flexors", index: 1),
            makeExercise(name: "Half Split", duration: 60, description: "Straighten the front leg from low lunge for hamstring stretch", index: 2),
            makeExercise(name: "Pigeon Pose", duration: 60, description: "Deep hip opener for the external rotators", index: 3),
            makeExercise(name: "Standing Split", duration: 45, description: "Lift the back leg to stretch the standing hamstring", index: 4),
            makeExercise(name: "Lizard Lunge", duration: 60, description: "Deep hip flexor opener with foot outside the hand", index: 5),
            makeExercise(name: "Seated Forward Fold", duration: 45, description: "Fold over legs to target the hamstrings", index: 6),
            makeExercise(name: "Butterfly", duration: 45, description: "Cool down with a grounding butterfly pose", index: 7)
        ],
        difficulty: .advanced
    )

    // MARK: - Hamstring Stretch

    static let hamstringStretch = Routine(
        id: "hamstring_stretch",
        name: "Hamstring Stretch",
        bodyArea: .hamstrings,
        description: "Lengthen tight hamstrings with a complete stretch sequence.",
        exercises: [
            makeExercise(name: "Standing Forward Fold", duration: 45, description: "Fold forward from the hips with soft knees", index: 0),
            makeExercise(name: "Seated Forward Fold", duration: 45, description: "Reach for the feet with a flat back", index: 1),
            makeExercise(name: "Supine Hamstring", duration: 30, description: "Lie back and extend one leg toward the ceiling", index: 2),
            makeExercise(name: "Standing Split", duration: 30, description: "Balance on one leg and fold over the standing leg", index: 3),
            makeExercise(name: "Pyramid Pose", duration: 45, description: "Long lunge position with straight front leg", index: 4),
            makeExercise(name: "Reclining Big Toe", duration: 30, description: "Hold the big toe and extend the leg skyward", index: 5),
            makeExercise(name: "Half Split", duration: 30, description: "From low lunge, straighten the front leg", index: 6),
            makeExercise(name: "Downward Dog", duration: 30, description: "Pedal the heels to stretch both hamstrings", index: 7)
        ],
        difficulty: .intermediate
    )
}
