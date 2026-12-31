package com.supperapp.money_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Chỉ hiện chữ app đã ghi sẵn; xem `HomeScreenWidget` bên Dart. */
class MonthWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val month = widgetData.getString("month", null)
        val views = RemoteViews(context.packageName, R.layout.month_widget).apply {
            val hasData = if (month == null) View.GONE else View.VISIBLE
            setTextViewText(R.id.widget_month, month ?: context.getString(R.string.widget_empty))
            setViewVisibility(R.id.widget_amounts, hasData)
            setViewVisibility(R.id.widget_add, hasData)
            setTextViewText(R.id.widget_expense_label, widgetData.getString("expense_label", ""))
            setTextViewText(R.id.widget_expense, widgetData.getString("expense", ""))
            setTextViewText(R.id.widget_income_label, widgetData.getString("income_label", ""))
            setTextViewText(R.id.widget_income, widgetData.getString("income", ""))
            setTextViewText(R.id.widget_add, widgetData.getString("add_label", ""))
            setOnClickPendingIntent(R.id.widget_root, open(context, "moneyapp://home"))
            setOnClickPendingIntent(R.id.widget_add, open(context, "moneyapp://add"))
        }
        appWidgetManager.updateAppWidget(appWidgetIds, views)
    }

    private fun open(context: Context, uri: String) =
        HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse(uri))
}
