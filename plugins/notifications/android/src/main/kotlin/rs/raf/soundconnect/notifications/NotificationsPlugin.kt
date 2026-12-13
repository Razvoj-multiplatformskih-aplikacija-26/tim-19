package rs.raf.soundconnect.notifications

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry
import kotlin.coroutines.Continuation
import kotlin.coroutines.resume
import kotlin.coroutines.suspendCoroutine

/**
 * Sistemska obaveštenja za SoundConnect: kanal, dozvola POST_NOTIFICATIONS (Android 13+) i prikaz.
 * Dart ga zove kroz [NotificationsHostApi] (Pigeon). Bez biblioteke sa pub.dev-a: samo Android API.
 */
class NotificationsPlugin :
    FlutterPlugin,
    ActivityAware,
    NotificationsHostApi,
    PluginRegistry.RequestPermissionsResultListener {

    private lateinit var context: Context
    private var activity: ActivityPluginBinding? = null
    private var pendingPermission: Continuation<NativeStatus>? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        NotificationsHostApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        NotificationsHostApi.setUp(binding.binaryMessenger, null)
    }

    // --- NotificationsHostApi (Dart -> Kotlin) ---

    override fun status(): NativeStatus = NativeStatus(
        availability = if (allowed()) NativeAvailability.AVAILABLE else NativeAvailability.DENIED,
        channelName = CHANNEL_NAME,
    )

    override suspend fun requestPermission(): NativeStatus {
        val current = activity?.activity
        if (allowed() || Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU || current == null) return status()
        return suspendCoroutine { continuation ->
            pendingPermission = continuation
            current.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), PERMISSION_REQUEST)
        }
    }

    override fun show(notice: NativeNotice): Boolean {
        if (!allowed()) return false
        val manager = context.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, CHANNEL_NAME, NotificationManager.IMPORTANCE_HIGH).apply {
                    description = CHANNEL_DESCRIPTION
                },
            )
        }
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val notification = builder
            .setSmallIcon(context.applicationInfo.icon)
            .setContentTitle(notice.title)
            .setContentText(notice.body)
            .setStyle(Notification.BigTextStyle().bigText(notice.body))
            .setAutoCancel(true)
            .setContentIntent(openApp(notice.id))
            .build()
        manager.notify(notice.id.hashCode(), notification)
        return true
    }

    // --- Dozvola ---

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != PERMISSION_REQUEST) return false
        pendingPermission?.resume(status())
        pendingPermission = null
        return true
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding
        binding.addRequestPermissionsResultListener(this)
    }

    override fun onDetachedFromActivity() {
        activity?.removeRequestPermissionsResultListener(this)
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    private fun allowed(): Boolean {
        val granted = Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
        return granted && context.getSystemService(NotificationManager::class.java).areNotificationsEnabled()
    }

    /** Dodir na obaveštenje otvara aplikaciju; odbijanje je na ekranu zahteva. */
    private fun openApp(id: String): PendingIntent? {
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return null
        launch.addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        return PendingIntent.getActivity(
            context,
            id.hashCode(),
            launch,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private companion object {
        const val CHANNEL_ID = "odbijene_operacije"
        const val CHANNEL_NAME = "Odbijene operacije"
        const val CHANNEL_DESCRIPTION = "Kada server odbije operaciju napravljenu bez mreže"
        const val PERMISSION_REQUEST = 4207
    }
}
