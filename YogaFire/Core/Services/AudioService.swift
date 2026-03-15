/*
 AudioService.swift
 Servicio de audio para Yoga Fire.
 Reproduce sonidos de campana al completar ejercicios y rutinas.
 Usa AVFoundation con sonidos del sistema para evitar assets externos.
*/

import AVFoundation
import UIKit

// MARK: - AudioService

/// Servicio de audio para retroalimentación sonora durante rutinas.
@MainActor
final class AudioService {

    static let shared = AudioService()
    private var audioPlayer: AVAudioPlayer?

    private init() {
        // Configurar sesión de audio para mezclar con música del usuario
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: .mixWithOthers)
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    // MARK: - Sonidos del Sistema

    /// Reproduce un sonido de "ding" al completar un ejercicio.
    func playExerciseComplete() {
        AudioServicesPlaySystemSound(1057) // "Tink" sonido del sistema
    }

    /// Reproduce un sonido de campanilla al completar una rutina.
    func playRoutineComplete() {
        AudioServicesPlaySystemSound(1013) // "Begin recording" sonido
    }

    /// Reproduce un tick de cuenta regresiva.
    func playCountdownTick() {
        AudioServicesPlaySystemSound(1104) // Tick sutil
    }

    /// Reproduce el inicio del ejercicio.
    func playExerciseStart() {
        AudioServicesPlaySystemSound(1057)
    }
}
