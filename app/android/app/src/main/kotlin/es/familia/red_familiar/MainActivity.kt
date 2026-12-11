package es.familia.red_familiar

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity: la necesita el bloqueo con huella (local_auth).
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Abierta desde el icono cuando ya había una Familink en marcha (por
        // ejemplo, desde el instalador): se usa la que ya estaba, para que
        // no queden dos en las apps recientes.
        if (!isTaskRoot && intent?.action == Intent.ACTION_MAIN && intent.hasCategory(Intent.CATEGORY_LAUNCHER)) {
            finish()
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "familink/app").setMethodCallHandler { call, result ->
            when (call.method) {
                // Al actualizar: esta versión se cierra y sale de las apps
                // recientes; el instalador va aparte y abre la nueva.
                "closeTask" -> {
                    result.success(null)
                    finishAndRemoveTask()
                }
                else -> result.notImplemented()
            }
        }
    }
}
