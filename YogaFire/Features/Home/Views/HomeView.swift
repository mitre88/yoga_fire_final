/*
 HomeView.swift
 Pantalla principal de Yoga Fire.
 Muestra la rutina destacada, búsqueda y grid de áreas del cuerpo.
*/

import SwiftUI
import SwiftData

// MARK: - HomeView

/// Vista principal del Home con rutina destacada y browser de áreas.
struct HomeView: View {

    @State private var viewModel = HomeViewModel()
    @State private var selectedRoutine: Routine? = nil
    @State private var appeared = false

    var body: some View {
        ScrollView {
            // Contenedor centrado con ancho máximo para iPad
            VStack(alignment: .leading, spacing: 24) {

                // MARK: - Header Featured Routine
                FeaturedRoutineCard(
                    routine: viewModel.featuredRoutine,
                    onTap: { selectedRoutine = viewModel.featuredRoutine }
                )
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)
                .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1), value: appeared)

                // MARK: - Search Bar
                SearchBar(text: $viewModel.searchText)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.2), value: appeared)

                // MARK: - Contenido filtrado o Browse por área
                if viewModel.isFiltering {
                    filteredResultsSection
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .opacity
                        ))
                } else {
                    browseByAreaSection
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
            // Ancho máximo para iPad: centrado
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle("Yoga Fire")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            appeared = true
        }
        .sheet(item: $selectedRoutine) { routine in
            RoutineDetailView(routine: routine)
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.isFiltering)
    }

    // MARK: - Browse By Area Section

    private var browseByAreaSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("BROWSE BY AREA")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .tracking(1)

            // Grid 3x2 de áreas
            let columns = [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ]

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(Array(viewModel.bodyAreas.enumerated()), id: \.element.id) { index, area in
                    BodyAreaCard(area: area) {
                        viewModel.toggleArea(area)
                    }
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                    .animation(
                        .spring(response: 0.4, dampingFraction: 0.8)
                        .delay(0.25 + Double(index) * 0.06),
                        value: appeared
                    )
                }
            }

            // Todas las rutinas sin filtro
            Text("ALL ROUTINES")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .tracking(1)
                .padding(.top, 8)

            routinesList(routines: viewModel.allRoutines, startDelay: 0.6)
        }
    }

    // MARK: - Filtered Results Section

    private var filteredResultsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("\(viewModel.filteredRoutines.count) routines found")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Spacer()

                Button("Clear") {
                    viewModel.clearFilters()
                }
                .font(.subheadline)
                .foregroundStyle(Color.yogaAccent)
            }

            if viewModel.filteredRoutines.isEmpty {
                ContentUnavailableView.search(text: viewModel.searchText)
                    .padding(.top, 32)
            } else {
                routinesList(routines: viewModel.filteredRoutines, startDelay: 0)
            }
        }
    }

    // MARK: - Routines List

    @ViewBuilder
    private func routinesList(routines: [Routine], startDelay: Double) -> some View {
        VStack(spacing: 12) {
            ForEach(Array(routines.enumerated()), id: \.element.id) { index, routine in
                RoutineRowCard(routine: routine) {
                    selectedRoutine = routine
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)
                .animation(
                    .spring(response: 0.4, dampingFraction: 0.8)
                    .delay(startDelay + Double(index) * 0.07),
                    value: appeared
                )
            }
        }
    }
}

// MARK: - SearchBar Component

/// Barra de búsqueda con estilo Yoga Fire.
struct SearchBar: View {
    @Binding var text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
                .font(.system(size: 16))

            TextField("Search for a routine", text: $text)
                .font(.body)
                .foregroundStyle(.primary)
                .autocorrectionDisabled()

            if !text.isEmpty {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        text = ""
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color.yogaCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - FeaturedRoutineCard

/// Card grande de la rutina destacada con ejercicios en patrón circular.
struct FeaturedRoutineCard: View {

    let routine: Routine
    let onTap: () -> Void

    var body: some View {
        Button(action: {
            HapticsManager.buttonTap()
            onTap()
        }) {
            ZStack {
                // Fondo con gradiente
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "#1A1A2E"),
                                Color(hex: "#16213E")
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                VStack(spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(routine.name.uppercased())
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)

                            Text(routine.formattedDuration)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white.opacity(0.7))
                                .tracking(1.5)
                        }

                        Spacer()

                        // Icono del área
                        Image(systemName: routine.bodyArea.symbolName)
                            .font(.system(size: 32))
                            .foregroundStyle(routine.bodyArea.color)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)

                    // Ejercicios en patrón circular
                    ExerciseCirclePattern(exercises: routine.exercises)
                        .padding(.bottom, 8)

                    // Botón START
                    HStack {
                        Spacer()
                        Label("START", systemImage: "play.fill")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 10)
                            .background(Color.yogaAccent)
                            .clipShape(Capsule())
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - ExerciseCirclePattern

/// Muestra los ejercicios de una rutina en un patrón de círculos horizontales.
struct ExerciseCirclePattern: View {
    let exercises: [Exercise]

    // Mostrar máximo 6 ejercicios en el patrón
    private var displayExercises: [Exercise] {
        Array(exercises.prefix(6))
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(Array(displayExercises.enumerated()), id: \.element.id) { index, exercise in
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(exercise.accentColor.opacity(0.25))
                                .frame(width: 52, height: 52)

                            Image(systemName: exercise.symbolName)
                                .font(.system(size: 20))
                                .foregroundStyle(exercise.accentColor)
                        }

                        Text(exercise.name.components(separatedBy: " ").first ?? "")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.7))
                            .lineLimit(1)
                    }
                }

                // Si hay más ejercicios, mostrar "+N"
                if exercises.count > 6 {
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.1))
                                .frame(width: 52, height: 52)

                            Text("+\(exercises.count - 6)")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                        }

                        Text("more")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - BodyAreaCard

/// Card de área del cuerpo para el grid.
struct BodyAreaCard: View {

    let area: BodyArea
    let onTap: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: {
            HapticsManager.buttonTap()
            onTap()
        }) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(area.color.opacity(0.2))
                        .frame(width: 56, height: 56)

                    Image(systemName: area.symbolName)
                        .font(.system(size: 24))
                        .foregroundStyle(area.color)
                }

                Text(area.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.yogaCardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

// MARK: - RoutineRowCard

/// Fila de rutina en listas horizontales.
struct RoutineRowCard: View {

    let routine: Routine
    let onTap: () -> Void

    var body: some View {
        Button(action: {
            HapticsManager.buttonTap()
            onTap()
        }) {
            HStack(spacing: 14) {
                // Ícono del área
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(routine.bodyArea.color.opacity(0.2))
                        .frame(width: 52, height: 52)

                    Image(systemName: routine.bodyArea.symbolName)
                        .font(.system(size: 22))
                        .foregroundStyle(routine.bodyArea.color)
                }

                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(routine.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)

                    Text(routine.formattedDuration)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                        .tracking(1)
                }

                Spacer()

                // Dificultad + chevron
                HStack(spacing: 8) {
                    Text(routine.difficulty.rawValue)
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundStyle(routine.difficulty.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(routine.difficulty.color.opacity(0.15))
                        .clipShape(Capsule())

                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(14)
            .background(Color.yogaCardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
    .modelContainer(for: [
        FavoriteRoutine.self,
        CompletedRoutine.self,
        UserStreak.self,
        ExerciseRecord.self
    ])
    .preferredColorScheme(.dark)
}
