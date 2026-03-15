/*
 HomeViewModel.swift
 ViewModel para la pantalla principal de Yoga Fire.
 Maneja búsqueda, filtrado por área y rutinas destacadas.
*/

import SwiftUI
import SwiftData

// MARK: - HomeViewModel

/// ViewModel de la pantalla Home.
@Observable
@MainActor
final class HomeViewModel {

    // MARK: - Estado público

    /// Texto de búsqueda actual
    var searchText: String = ""
    /// Área del cuerpo seleccionada para filtrar (nil = todas)
    var selectedArea: BodyArea? = nil
    /// Indica si se está cargando
    var isLoading: Bool = false

    // MARK: - Datos

    /// Todas las rutinas disponibles
    let allRoutines: [Routine] = RoutineDataProvider.allRoutines

    /// Áreas del cuerpo disponibles (excluye Wake Up del grid de áreas)
    let bodyAreas: [BodyArea] = BodyArea.allCases.filter { $0 != .wakeUp }

    /// Rutina destacada (siempre Wake Up como la principal)
    var featuredRoutine: Routine { RoutineDataProvider.wakeUp }

    // MARK: - Computadas

    /// Rutinas filtradas por búsqueda y/o área seleccionada.
    var filteredRoutines: [Routine] {
        allRoutines.filter { routine in
            let matchesSearch = searchText.isEmpty ||
                routine.name.localizedCaseInsensitiveContains(searchText) ||
                routine.bodyArea.rawValue.localizedCaseInsensitiveContains(searchText)

            let matchesArea = selectedArea == nil || routine.bodyArea == selectedArea

            return matchesSearch && matchesArea
        }
    }

    /// Si hay texto de búsqueda o área seleccionada, mostrar resultados filtrados.
    var isFiltering: Bool {
        !searchText.isEmpty || selectedArea != nil
    }

    // MARK: - Acciones

    /// Selecciona o deselecciona un área del cuerpo.
    func toggleArea(_ area: BodyArea) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if selectedArea == area {
                selectedArea = nil
            } else {
                selectedArea = area
                HapticsManager.selection()
            }
        }
    }

    /// Limpia todos los filtros.
    func clearFilters() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            searchText = ""
            selectedArea = nil
        }
    }
}
