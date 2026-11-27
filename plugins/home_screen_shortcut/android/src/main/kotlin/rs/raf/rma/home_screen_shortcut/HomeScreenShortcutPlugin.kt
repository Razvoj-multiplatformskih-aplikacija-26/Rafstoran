package rs.raf.rma.home_screen_shortcut

import android.content.Context
import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.drawable.Icon
import android.net.Uri
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin

class HomeScreenShortcutPlugin : FlutterPlugin, ShortcutApi {
    private lateinit var context: Context

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        ShortcutApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        ShortcutApi.setUp(binding.binaryMessenger, null)
    }

    override fun requestPin(shortcut: ShortcutMessage): PinResult {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return PinResult.NOT_SUPPORTED
        val manager = context.getSystemService(ShortcutManager::class.java)
        if (manager == null || !manager.isRequestPinShortcutSupported) return PinResult.NOT_SUPPORTED
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: return PinResult.NOT_SUPPORTED
        val open = Intent(Intent.ACTION_VIEW, Uri.parse(shortcut.link)).setComponent(launch.component)
        val info = ShortcutInfo.Builder(context, shortcut.id)
            .setShortLabel(shortcut.shortLabel)
            .setLongLabel(shortcut.longLabel)
            .setIcon(Icon.createWithResource(context, context.applicationInfo.icon))
            .setIntent(open)
            .build()
        return if (manager.requestPinShortcut(info, null)) PinResult.REQUESTED else PinResult.NOT_SUPPORTED
    }
}
