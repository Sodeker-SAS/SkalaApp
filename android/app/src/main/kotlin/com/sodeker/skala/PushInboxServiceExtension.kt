package com.sodeker.skala

import android.content.Context
import android.util.Log
import com.onesignal.notifications.INotificationReceivedEvent
import com.onesignal.notifications.INotificationServiceExtension
import org.json.JSONObject

// Fix: OneSignal ejecuta esta extensión al llegar cada push, aunque la app esté
// cerrada o sin segundo plano. La guarda en FlutterSharedPreferences (una clave
// por notificación, sin pisar otras) para que Dart la pase a la bandeja.
// No llama preventDefault: la push se sigue mostrando en la barra.
class PushInboxServiceExtension : INotificationServiceExtension {
    override fun onNotificationReceived(event: INotificationReceivedEvent) {
        try {
            val notification = event.notification
            val id = notification.notificationId
            if (id.isNullOrBlank()) return

            val data = JSONObject()
            val additional = notification.additionalData
            if (additional != null) {
                val keys = additional.keys()
                while (keys.hasNext()) {
                    val key = keys.next()
                    data.put(key, additional.opt(key)?.toString() ?: "")
                }
            }

            val json = JSONObject()
                .put("id", id)
                .put("title", notification.title ?: "")
                .put("body", notification.body ?: "")
                .put("receivedAtMillis", System.currentTimeMillis())
                .put("data", data)

            event.context
                .getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putString("$KEY_PREFIX$id", json.toString())
                .apply()
        } catch (e: Exception) {
            Log.w(TAG, "No se pudo guardar la push en la bandeja", e)
        }
    }

    companion object {
        private const val TAG = "PushInboxExtension"

        // Mismo archivo y prefijo "flutter." que usa shared_preferences (API legacy).
        private const val PREFS_NAME = "FlutterSharedPreferences"

        // Debe coincidir con NativePushInboxLocalDatasource.keyPrefix en Dart.
        private const val KEY_PREFIX = "flutter.push_inbox_native_"
    }
}
