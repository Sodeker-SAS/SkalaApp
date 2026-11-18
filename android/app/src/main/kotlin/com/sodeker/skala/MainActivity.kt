// Fix: namespace/applicationId en build.gradle.kts apuntan a com.sodeker.skala;
// MainActivity seguía en com.example.skala y Android no encontraba la clase al iniciar.
package com.sodeker.skala

import android.content.Context
import android.content.res.Configuration
import io.flutter.embedding.android.FlutterActivity
import java.util.Locale

// Fix: el menú nativo de selección de texto (Cortar/Copiar/Pegar) sigue el
// locale de la Activity, no el supportedLocales de Flutter; se fuerza a
// español acá para que no dependa del idioma del sistema del teléfono.
class MainActivity : FlutterActivity() {
    override fun attachBaseContext(newBase: Context) {
        val locale = Locale("es")
        Locale.setDefault(locale)
        val config = Configuration(newBase.resources.configuration)
        config.setLocale(locale)
        super.attachBaseContext(newBase.createConfigurationContext(config))
    }
}
