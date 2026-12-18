package com.example.shopbud

import android.Manifest
import android.app.Activity
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

private const val CANAL = "compra_ativa"
private const val ID_AVISO = 1
private const val EXTRA_COMPRA = "shopbud.compra"
private const val DISPENSADA = "dispensada"

private fun NotificationManager.exibeCompra(compra: Long): Boolean =
    activeNotifications.any {
        it.id == ID_AVISO && it.notification.extras.getLong(EXTRA_COMPRA, -1) == compra
    }

class DispensaAvisoCompra : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val compra = intent.getLongExtra(EXTRA_COMPRA, -1)
        if (compra > 0) {
            val preferencias = context.getSharedPreferences(CANAL, Context.MODE_PRIVATE)
            // Um broadcast atrasado não deve substituir a dispensa de uma compra posterior.
            if (compra >= preferencias.getLong(DISPENSADA, -1)) {
                preferencias.edit().putLong(DISPENSADA, compra).apply()
            }
            val avisos = context.getSystemService(NotificationManager::class.java)
            if (avisos.exibeCompra(compra)) avisos.cancel(ID_AVISO)
        }
    }
}

class AvisoCompra(private val activity: Activity) {
    companion object {
        const val PEDIDO_PERMISSAO = 4852

        fun consumirToque(intent: Intent?): Long? {
            val compra = intent?.getLongExtra(EXTRA_COMPRA, -1) ?: return null
            if (compra <= 0 || intent.action != "shopbud.retomar.$compra") return null
            intent.removeExtra(EXTRA_COMPRA)
            return compra
        }
    }

    private val preferencias = activity.getSharedPreferences(CANAL, Context.MODE_PRIVATE)
    private val avisos = activity.getSystemService(NotificationManager::class.java)

    fun registrarRespostaPermissao(resultado: IntArray) {
        if (resultado.firstOrNull() == PackageManager.PERMISSION_DENIED) {
            preferencias.edit().putBoolean("permissao_recusada", true).apply()
        }
    }

    fun sincronizar(compra: Long?, loja: String?) {
        if (compra == null) {
            avisos.cancel(ID_AVISO)
            return
        }
        if (preferencias.getLong(DISPENSADA, -1) == compra) {
            avisos.cancel(ID_AVISO)
            return
        }
        if (Build.VERSION.SDK_INT >= 26) {
            avisos.createNotificationChannel(NotificationChannel(CANAL, "Compra em andamento", NotificationManager.IMPORTANCE_LOW))
        }
        if (Build.VERSION.SDK_INT >= 33 && activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
            if (!preferencias.getBoolean("permissao_recusada", false) &&
                preferencias.getLong("ultimo_pedido", -1) != compra) {
                preferencias.edit().putLong("ultimo_pedido", compra).apply()
                activity.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), PEDIDO_PERMISSAO)
            }
            return
        }
        if (!NotificationManagerCompat.from(activity).areNotificationsEnabled() || avisos.exibeCompra(compra)) return
        val flags = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        val abrir = Intent(activity, MainActivity::class.java).apply {
            action = "shopbud.retomar.$compra"
            putExtra(EXTRA_COMPRA, compra)
            addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        }
        val dispensar = Intent(activity, DispensaAvisoCompra::class.java).apply {
            action = "shopbud.dispensar.$compra"
            putExtra(EXTRA_COMPRA, compra)
        }
        val aviso = NotificationCompat.Builder(activity, CANAL)
            .setSmallIcon(R.drawable.ic_compra)
            .setContentTitle("Compra em andamento")
            .setContentText("Retomar a compra em $loja")
            .setOnlyAlertOnce(true)
            .addExtras(Bundle().apply { putLong(EXTRA_COMPRA, compra) })
            .setContentIntent(PendingIntent.getActivity(activity, 0, abrir, flags))
            .setDeleteIntent(PendingIntent.getBroadcast(activity, 0, dispensar, flags))
            .build()
        avisos.notify(ID_AVISO, aviso)
    }
}
