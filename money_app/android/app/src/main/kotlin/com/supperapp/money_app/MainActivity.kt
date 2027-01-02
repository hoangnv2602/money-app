package com.supperapp.money_app

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Hộp hỏi vân tay của AndroidX chỉ gắn được vào FragmentActivity.
class MainActivity : FlutterFragmentActivity() {
    private var onBankNotification: (() -> Unit)? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "supper_app/bank_notifications")
        channel.setMethodCallHandler(BankNotificationChannel(applicationContext))
        onBankNotification = { runOnUiThread { channel.invokeMethod("changed", null) } }
        BankNotificationStore.onAdded = onBankNotification
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        // Android có thể dựng màn mới trước khi huỷ màn cũ, đừng gỡ nhầm của màn mới.
        if (BankNotificationStore.onAdded === onBankNotification) BankNotificationStore.onAdded = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
