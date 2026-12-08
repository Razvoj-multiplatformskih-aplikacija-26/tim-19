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
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

/**
 * Sistemska obaveštenja za SoundConnect: kanal, dozvola POST_NOTIFICATIONS (Android 13+), prikaz i dodir.
 * Dart ga zove kroz [NotificationsHostApi] (Pigeon); dodir na obaveštenje javlja Dartu kroz
 * [NotificationsFlutterApi]. Bez biblioteke sa pub.dev-a: samo Android API.
 */
class NotificationsPlugin :
    FlutterPlugin,
    ActivityAware,
    NotificationsHostApi,
    PluginRegistry.RequestPermissionsResultListener,
    PluginRegistry.NewIntentListener {

    private lateinit var context: Context
    private lateinit var flutterApi: NotificationsFlutterApi
    private var activity: ActivityPluginBinding? = null
    private var pendingPermission: Continuation<NativeStatus>? = null
    private var launchRequest: String? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        NotificationsHostApi.setUp(binding.binaryMessenger, this)
        flutterApi = NotificationsFlutterApi(binding.binaryMessenger)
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
            .setContentIntent(openApp(notice))
            .build()
        manager.notify(notice.id.hashCode(), notification)
        return true
    }

    override fun takeLaunchRequest(): String? = launchRequest.also { launchRequest = null }

    // --- Dozvola i dodir ---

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

    /** Dodir dok aplikacija radi: Kotlin javlja Dartu, ekran otvara zahtev. */
    override fun onNewIntent(intent: Intent): Boolean {
        val requestId = intent.getStringExtra(EXTRA_REQUEST) ?: return false
        CoroutineScope(Dispatchers.Main).launch {
            runCatching { flutterApi.noticeOpened(requestId) }
        }
        return true
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding
        binding.addRequestPermissionsResultListener(this)
        binding.addOnNewIntentListener(this)
        // Dodir dok je aplikacija bila ugašena: Dart ga preuzima kada bude spreman.
        launchRequest = binding.activity.intent?.getStringExtra(EXTRA_REQUEST)
    }

    override fun onDetachedFromActivity() {
        activity?.removeRequestPermissionsResultListener(this)
        activity?.removeOnNewIntentListener(this)
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    private fun allowed(): Boolean {
        val granted = Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
        return granted && context.getSystemService(NotificationManager::class.java).areNotificationsEnabled()
    }

    private fun openApp(notice: NativeNotice): PendingIntent? {
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return null
        launch.addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        notice.requestId?.let { launch.putExtra(EXTRA_REQUEST, it) }
        return PendingIntent.getActivity(
            context,
            notice.id.hashCode(),
            launch,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private companion object {
        const val CHANNEL_ID = "odbijene_operacije"
        const val CHANNEL_NAME = "Odbijene operacije"
        const val CHANNEL_DESCRIPTION = "Kada server odbije operaciju napravljenu bez mreže"
        const val EXTRA_REQUEST = "rs.raf.soundconnect.notifications.REQUEST"
        const val PERMISSION_REQUEST = 4207
    }
}
