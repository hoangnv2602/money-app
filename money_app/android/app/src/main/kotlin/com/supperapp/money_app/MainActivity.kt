package com.supperapp.money_app

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Hộp hỏi vân tay của AndroidX chỉ gắn được vào FragmentActivity.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "supper_app/bank_notifications")
            .setMethodCallHandler(BankNotificationChannel(applicationContext))
    }
}
