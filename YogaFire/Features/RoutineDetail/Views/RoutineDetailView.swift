/*
 RoutineDetailView.swift
 Vista de detalle de una rutina en Yoga Fire.
 Muestra la lista de ejercicios, información y botón START.
*/

import SwiftUI
import SwiftData

// MARK: - RoutineDetailView

/// Vista de detalle de una rutina con lista de ejercicios.
struct RoutineDetailView: View {

    let routine: Routine

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query private var favorites: [FavoriteRoutine]

    @State private var showTimer = false
    @State private var appeared = false

    /// Si la rutina está marcada como favorita.
    private var isFavorite: Bool {
        favorites.contains { $0.routineId == routine.id }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    // MARK: - Header Info
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label(routine.formattedDuration, systemImage: "clock")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)

                            Spacer()

                            // Dificultad
                            Text(routine.difficulty.rawValue)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundStyle(routine.difficulty.color)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(routine.difficulty.color.opacity(0.15))
                                .clipShape(Capsule())
                        }

                        Text(routine.description)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 16)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 16)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1), value: appeared)

                    // MARK: - Lista de Ejercicios
                    VStack(spacing: 0) {
                        ForEach(Array(routine.exercises.enumerated()), id: \.element.id) { index, exercise in
                            ExerciseRowView(exercise: exercise, index: index + 1)
                                .opacity(appeared ? 1 : 0)
                                .offset(y: appeared ? 0 : 16)
                                .animation(
                                    .spring(response: 0.4, dampingFraction: 0.8)
                                    .delay(0.15 + Double(index) * 0.06),
                                    value: appeared
                                )

                            if index < routine.exercises.count - 1 {
                                Divider()
                                    .padding(.leading, 74)
                            }
                        }
                    }
                    .background(Color.yogaCardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 16)

                    // MARK: - Share Button
                    ShareLink(item: shareText) {
                        Label("Share Routine", systemImage: "square.and.arrow.up")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.yogaCardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal, 16)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.6), value: appeared)

                    // MARK: - START Button
                    Button {
                        HapticsManager.buttonTap()
                        showTimer = true
                    } label: {
                        Text("START")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.yogaAccent)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.7), value: appeared)
                }
            }
            .navigationTitle(routine.name)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                            .font(.title3)
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        toggleFavorite()
                    } label: {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .foregroundStyle(isFavorite ? .red : .secondary)
                            .font(.title3)
                            .symbolEffect(.bounce, value: isFavorite)
                    }
                }
            }
        }
        .onAppear { appeared = true }
        .fullScreenCover(isPresented: $showTimer) {
            ExerciseTimerView(routine: routine)
        }
    }

    // MARK: - Acciones

    private func toggleFavorite() {
        HapticsManager.favoriteToggled()

        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            if isFavorite {
                // Eliminar de favoritos
                if let favorite = favorites.first(where: { $0.routineId == routine.id }) {
                    modelContext.delete(favorite)
                }
            } else {
                // Agregar a favoritos
                let newFavorite = FavoriteRoutine(routineId: routine.id)
                modelContext.insert(newFavorite)
            }
        }
    }

    private var shareText: String {
        """
        Check out this \(routine.name) routine from Yoga Fire!
        \(routine.formattedDuration) · \(routine.exercises.count) exercises
        \(routine.description)
        """
    }

    private func shareRoutine() {
        // Handled via ShareLink in the view
    }
}

// MARK: - ExerciseRowView

/// Fila individual de ejercicio en la lista de detalle.
struct ExerciseRowView: View {

    let exercise: Exercise
    let index: Int

    var body: some View {
        HStack(spacing: 14) {
            // Número + ícono
            ZStack {
                Circle()
                    .fill(exercise.accentColor.opacity(0.2))
                    .frame(width: 44, height: 44)

                Image(systemName: exercise.symbolName)
                    .font(.system(size: 18))
                    .foregroundStyle(exercise.accentColor)
            }

            // Nombre y descripción
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name)
                    .font(.headline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)

                Text(exercise.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            // Duración
            Text(exercise.formattedDuration)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

#Preview {
    RoutineDetailView(routine: RoutineDataProvider.lowerBack1)
        .modelContainer(for: [
            FavoriteRoutine.self,
            CompletedRoutine.self,
            UserStreak.self
        ])
        .preferredColorScheme(.dark)
}
