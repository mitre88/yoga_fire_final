/*
 BookmarksView.swift
 Vista de rutinas guardadas como favoritas en Yoga Fire.
 Muestra una lista de las rutinas que el usuario ha marcado con corazón.
*/

import SwiftUI
import SwiftData

// MARK: - BookmarksView

/// Vista de rutinas favoritas del usuario.
struct BookmarksView: View {

    @Query private var favorites: [FavoriteRoutine]

    @State private var selectedRoutine: Routine? = nil
    @State private var appeared = false

    /// Rutinas favoritas (filtradas de los datos estáticos usando los IDs persistidos).
    private var favoriteRoutines: [Routine] {
        let favoriteIds = Set(favorites.map { $0.routineId })
        return RoutineDataProvider.allRoutines.filter { favoriteIds.contains($0.id) }
    }

    var body: some View {
        ScrollView {
            // Contenedor centrado con ancho máximo para iPad
            Group {
                if favoriteRoutines.isEmpty {
                    // Estado vacío
                    VStack(spacing: 20) {
                        Spacer(minLength: 80)

                        Image(systemName: "bookmark.slash")
                            .font(.system(size: 56))
                            .foregroundStyle(.secondary)

                        VStack(spacing: 8) {
                            Text("No saved routines yet")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundStyle(.primary)

                            Text("Tap the heart on any routine to save it here for quick access.")
                                .font(.body)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                    }
                } else {
                    VStack(spacing: 12) {
                        ForEach(Array(favoriteRoutines.enumerated()), id: \.element.id) { index, routine in
                            RoutineRowCard(routine: routine) {
                                selectedRoutine = routine
                            }
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(
                                .spring(response: 0.4, dampingFraction: 0.8)
                                .delay(Double(index) * 0.08),
                                value: appeared
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 32)
                }
            }
            // Ancho máximo para iPad: centrado
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("Bookmarks")
        .navigationBarTitleDisplayMode(.large)
        .onAppear { appeared = true }
        .sheet(item: $selectedRoutine) { routine in
            RoutineDetailView(routine: routine)
        }
    }
}

#Preview {
    NavigationStack {
        BookmarksView()
    }
    .modelContainer(for: [
        FavoriteRoutine.self,
        CompletedRoutine.self,
        UserStreak.self
    ])
    .preferredColorScheme(.dark)
}
