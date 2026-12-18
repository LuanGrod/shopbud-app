package com.example.shopbud

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import org.vosk.Model
import org.vosk.Recognizer
import org.vosk.android.StorageService

class MainActivity : FlutterActivity() {
    private var canalAvisos: MethodChannel? = null

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        canalAvisos?.invokeMethod("verificarToque", null)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == AvisoCompra.PEDIDO_PERMISSAO) {
            AvisoCompra(this).registrarRespostaPermissao(grantResults)
            canalAvisos?.invokeMethod("reconciliar", null)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        val aviso = AvisoCompra(this)
        canalAvisos = MethodChannel(messenger, "shopbud/aviso").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "consumirToque" -> result.success(AvisoCompra.consumirToque(intent))
                    "sincronizar" -> {
                        aviso.sincronizar(call.argument<Number>("id")?.toLong(), call.argument<String>("loja"))
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
        val context = applicationContext
        MethodChannel(messenger, "shopbud/ditado", io.flutter.plugin.common.StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue()).setMethodCallHandler { call, result ->
            if (call.method != "transcrever") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val pcm = call.arguments as? ByteArray
            if (pcm == null || pcm.isEmpty()) {
                result.success("")
                return@setMethodCallHandler
            }
            try {
                val path = StorageService.sync(context, "vosk-model-small-pt-0.3", "ditado")
                val palavras = mutableListOf<String>()
                Model(path).use { model ->
                    Recognizer(model, 16000f).use { reconhecedor ->
                        // Segmentos concluídos precisam ser coletados antes do resultado final.
                        for (offset in pcm.indices step 8000) {
                            val trecho = pcm.copyOfRange(offset, minOf(offset + 8000, pcm.size))
                            if (reconhecedor.acceptWaveForm(trecho, trecho.size)) {
                                palavras += JSONObject(reconhecedor.result).optString("text")
                            }
                        }
                        palavras += JSONObject(reconhecedor.finalResult).optString("text")
                    }
                }
                result.success(palavras.filter { it.isNotBlank() }.joinToString(" "))
            } catch (error: Exception) {
                result.error("ditado_indisponivel", "Falha no reconhecimento local", null)
            } catch (error: LinkageError) {
                result.error("motor_indisponivel", "Motor de ditado indisponível", null)
            }
        }
    }
}
