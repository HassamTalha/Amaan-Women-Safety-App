package com.hassamtalha.amaan_sms

import android.Manifest
import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.telephony.SmsManager
import android.telephony.TelephonyManager
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicInteger

class AmaanSmsPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    private val main = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        // The application context keeps this usable from a service with no activity.
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "com.hassamtalha.amaan_sms")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "canSend" -> result.success(canSend())
            "networkCountry" -> result.success(networkCountry())
            "send" -> send(call.argument("to"), call.argument("text"), result)
            else -> result.notImplemented()
        }
    }

    private fun canSend(): Boolean =
        context.packageManager.hasSystemFeature(PackageManager.FEATURE_TELEPHONY)

    /** Where the phone is, according to the network it is on. Needs no permission and no internet. */
    private fun networkCountry(): String? {
        val telephony = context.getSystemService(TelephonyManager::class.java) ?: return null
        return telephony.networkCountryIso?.takeIf { it.length == 2 }
            ?: telephony.simCountryIso?.takeIf { it.length == 2 }
    }

    private fun send(to: String?, text: String?, result: MethodChannel.Result) {
        if (to.isNullOrBlank() || text.isNullOrBlank()) return result.error("badNumber", null, null)
        if (!canSend()) return result.error("notSupported", null, null)
        val granted = ContextCompat.checkSelfPermission(context, Manifest.permission.SEND_SMS)
        if (granted != PackageManager.PERMISSION_GRANTED) return result.error("noPermission", null, null)

        try {
            val sms = smsManager()
            val parts = sms.divideMessage(text)
            val report = SentReport(parts.size, result)
            val action = "${context.packageName}.SMS_SENT.${requests.incrementAndGet()}"
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            val sent = ArrayList<PendingIntent>(parts.indices.map { part ->
                val intent = Intent(action).setPackage(context.packageName)
                PendingIntent.getBroadcast(context, part, intent, flags)
            })
            // The result comes from the system on our own PendingIntent, so no other app can reach this.
            ContextCompat.registerReceiver(
                context, report, IntentFilter(action), ContextCompat.RECEIVER_NOT_EXPORTED,
            )
            main.postDelayed(report.timeout, TIMEOUT_MS)
            sms.sendMultipartTextMessage(to, null, parts, sent, null)
        } catch (_: IllegalArgumentException) {
            result.error("badNumber", null, null)
        } catch (_: SecurityException) {
            result.error("noPermission", null, null)
        } catch (error: UnsupportedOperationException) {
            result.error("notSupported", error.message, null)
        }
    }

    @Suppress("DEPRECATION")
    private fun smsManager(): SmsManager =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getSystemService(SmsManager::class.java)
        } else {
            SmsManager.getDefault()
        }

    /** Waits for every part of one message, then answers Dart exactly once. */
    private inner class SentReport(
        private var waitingFor: Int,
        private val result: MethodChannel.Result,
    ) : BroadcastReceiver() {
        private var done = false
        val timeout = Runnable { finish("timedOut") }

        override fun onReceive(receiverContext: Context, intent: Intent) {
            when (resultCode) {
                Activity.RESULT_OK -> if (--waitingFor == 0) finish(null)
                SmsManager.RESULT_ERROR_NO_SERVICE -> finish("noService")
                SmsManager.RESULT_ERROR_RADIO_OFF -> finish("airplaneMode")
                else -> finish("unknown")
            }
        }

        private fun finish(error: String?) {
            if (done) return
            done = true
            main.removeCallbacks(timeout)
            context.unregisterReceiver(this)
            if (error == null) result.success(null) else result.error(error, null, null)
        }
    }

    private companion object {
        const val TIMEOUT_MS = 12_000L
        val requests = AtomicInteger()
    }
}
