// Fix: namespace/applicationId en build.gradle.kts apuntan a com.sodeker.skala;
// MainActivity seguía en com.example.skala y Android no encontraba la clase al iniciar.
package com.sodeker.skala

import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity()
