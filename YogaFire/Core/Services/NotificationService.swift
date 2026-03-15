/*
 NotificationService.swift
 Servicio para gestionar notificaciones locales de Yoga Fire.
 Envía recordatorios diarios para proteger el streak del usuario.
*/

import UserNotifications
import Foundation

// MARK: - NotificationService

/// Servicio centralizado para solicitar permisos y programar notificaciones locales.
@MainActor
final class NotificationService {

    static let shared = NotificationService()
    private init() {}

    // MARK: - Permisos

    /// Solicita autorización para enviar notificaciones al usuario.
    /// - Returns: true si se otorgó el permiso
    func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            return false
        }
    }

    /// Verifica si las notificaciones están autorizadas.
    func isAuthorized() async -> Bool {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return settings.authorizationStatus == .authorized
    }

    // MARK: - Programar Notificaciones

    /// Programa un recordatorio diario para proteger el streak.
    /// - Parameter hour: Hora del día (0-23) para la notificación
    func scheduleStreakReminder(hour: Int = 20) async {
        // Cancelar notificaciones previas para evitar duplicados
        await cancelAllStreakReminders()

        let content = UNMutableNotificationContent()
        content.title = "Protect your streak!"
        content.body = "Don't forget to complete your daily stretching routine."
        content.sound = .default
        content.badge = 1

        // Trigger diario a la hora especificada
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: "yoga_fire_streak_reminder",
            content: content,
            trigger: trigger
        )

        let center = UNUserNotificationCenter.current()
        try? await center.add(request)
    }

    /// Cancela todas las notificaciones de recordatorio de streak.
    func cancelAllStreakReminders() async {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: ["yoga_fire_streak_reminder"]
        )
    }

    /// Programa una notificación de felicitación inmediata al completar una rutina.
    func sendCompletionNotification(routineName: String) async {
        let content = UNMutableNotificationContent()
        content.title = "Congrats! Routine completed"
        content.body = "You finished '\(routineName)'. Keep up the great work!"
        content.sound = UNNotificationSound.default

        // Trigger inmediato (1 segundo)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "yoga_fire_completion_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )

        try? await UNUserNotificationCenter.current().add(request)
    }
}
