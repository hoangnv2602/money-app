package com.supperapp.money_app

import android.app.Notification
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.provider.Settings
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.text.Normalizer
import java.util.UUID

/**
 * Android đưa vào đây thông báo của MỌI app, nên phải lọc ngay từ dòng đầu: chỉ app ngân hàng trong danh sách,
 * chỉ tin có số tiền, không bao giờ giữ mã OTP, và chỉ khi người dùng đã bật trong app.
 */
class BankNotificationService : NotificationListenerService() {
    override fun onNotificationPosted(sbn: StatusBarNotification) {
        if (sbn.packageName !in BANKS) return
        if (sbn.notification.flags and Notification.FLAG_GROUP_SUMMARY != 0) return
        if (!BankNotificationStore.isActive(this)) return

        val extras = sbn.notification.extras
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty()
        val text = (extras.getCharSequence(Notification.EXTRA_BIG_TEXT)
            ?: extras.getCharSequence(Notification.EXTRA_TEXT))?.toString().orEmpty()

        val plain = plain("$title $text")
        if (!MONEY.containsMatchIn(plain) || SECRET.containsMatchIn(plain)) return

        BankNotificationStore.add(this, sbn.packageName, title, text, sbn.postTime)
    }

    companion object {
        /** Phải khớp `BankNotificationParser.bankNames` bên Dart. */
        private val BANKS = setOf(
            "com.VCB",
            "com.vietinbank.ipay",
            "com.vnpay.bidv",
            "com.vnpay.Agribank3g",
            "vn.com.techcombank.bb.app",
            "com.mbmobile",
            "mobile.acb.com.vn",
            "com.vnpay.vpbankonline",
            "com.tpb.mb.gprsandroid",
            "com.vib.myvib2",
            "com.sacombank.ewallet",
            "ops.namabank.com.vn",
            "com.mservice.momotransfer",
            "vn.com.vng.zalopay",
            "com.bplus.vtpay",
        )

        private val MONEY = Regex("""\d[.,]\d{3}|\d\s*(vnd|d)\b""")
        private val SECRET = Regex("""\botp\b|ma xac thuc|ma xac nhan""")

        private fun plain(text: String) = Normalizer.normalize(text.lowercase(), Normalizer.Form.NFD)
            .replace(Regex("""\p{Mn}+"""), "")
            .replace('đ', 'd')
    }
}

/** Nằm ở `noBackupFilesDir` để không bị Android sao lưu lên Google Drive. */
object BankNotificationStore {
    private const val MAX_ITEMS = 200
    private const val REPEAT_WINDOW_MS = 2 * 60 * 1000L

    /** App đang mở thì báo cho màn hình nạp lại; đang đóng thì null. */
    @Volatile
    var onAdded: (() -> Unit)? = null

    private fun file(context: Context) = File(context.noBackupFilesDir, "bank_notifications.json")

    private fun read(context: Context): JSONObject = try {
        JSONObject(file(context).readText())
    } catch (_: Exception) {
        JSONObject()
    }

    private fun items(root: JSONObject): List<JSONObject> {
        val array = root.optJSONArray("items") ?: JSONArray()
        return List(array.length()) { array.getJSONObject(it) }
    }

    private fun write(context: Context, active: Boolean, items: List<JSONObject>) {
        val root = JSONObject().put("active", active).put("items", JSONArray(items))
        val target = file(context)
        val temp = File(target.path + ".tmp")
        temp.writeText(root.toString())
        temp.renameTo(target)
    }

    @Synchronized
    fun isActive(context: Context) = read(context).optBoolean("active")

    @Synchronized
    fun add(context: Context, packageName: String, title: String, text: String, postedAt: Long) {
        val root = read(context)
        if (!root.optBoolean("active")) return
        val items = items(root)

        // App ngân hàng hay đăng lại chính thông báo đó khi cập nhật biểu tượng hay số đếm.
        val repeated = items.any {
            it.getString("packageName") == packageName &&
                it.getString("text") == text &&
                Math.abs(postedAt - it.getLong("postedAt")) < REPEAT_WINDOW_MS
        }
        if (repeated) return

        val item = JSONObject()
            .put("id", UUID.randomUUID().toString())
            .put("packageName", packageName)
            .put("title", title)
            .put("text", text)
            .put("postedAt", postedAt)
        write(context, true, (items + item).takeLast(MAX_ITEMS))
        onAdded?.invoke()
    }

    @Synchronized
    fun list(context: Context): List<Map<String, Any>> = items(read(context)).map {
        mapOf(
            "id" to it.getString("id"),
            "packageName" to it.getString("packageName"),
            "title" to it.getString("title"),
            "text" to it.getString("text"),
            "postedAt" to it.getLong("postedAt"),
        )
    }

    @Synchronized
    fun remove(context: Context, ids: Set<String>) {
        val root = read(context)
        write(context, root.optBoolean("active"), items(root).filter { it.getString("id") !in ids })
    }

    @Synchronized
    fun setActive(context: Context, active: Boolean) =
        write(context, active, if (active) items(read(context)) else emptyList())
}

/** Trả lời `BankNotificationDataSource` bên Dart. */
class BankNotificationChannel(private val context: Context) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "list" -> result.success(BankNotificationStore.list(context))
            "remove" -> {
                BankNotificationStore.remove(context, call.arguments<List<String>>().orEmpty().toSet())
                result.success(null)
            }
            "isOn" -> result.success(BankNotificationStore.isActive(context) && isAllowed())
            "turnOn" -> {
                BankNotificationStore.setActive(context, true)
                if (!isAllowed()) {
                    context.startActivity(
                        Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    )
                }
                result.success(null)
            }
            "turnOff" -> {
                BankNotificationStore.setActive(context, false)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun isAllowed(): Boolean {
        val service = ComponentName(context, BankNotificationService::class.java)
        val allowed = Settings.Secure.getString(context.contentResolver, "enabled_notification_listeners")
        return allowed.orEmpty().split(':').any { ComponentName.unflattenFromString(it) == service }
    }
}
