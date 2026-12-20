package com.bunleng.daybook

import android.content.Context
import android.content.res.ColorStateList
import android.graphics.drawable.ColorDrawable
import android.graphics.drawable.LayerDrawable
import android.view.ContextThemeWrapper
import android.view.View
import com.google.android.material.bottomnavigation.BottomNavigationView
import com.google.android.material.navigation.NavigationBarView
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

class DaybookTabsFactory(private val messenger: BinaryMessenger) :
    PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView =
        DaybookTabs(context, messenger, viewId, args as Map<*, *>)
}

private class DaybookTabs(
    context: Context, messenger: BinaryMessenger, viewId: Int, config: Map<*, *>
) : PlatformView {
    private val channel = MethodChannel(messenger, "daybook/tabs/$viewId")
    private val bar = BottomNavigationView(ContextThemeWrapper(context,
        if (config["dark"] == true) com.google.android.material.R.style.Theme_Material3_Dark_NoActionBar
        else com.google.android.material.R.style.Theme_Material3_Light_NoActionBar
    ))
    private val icons = intArrayOf(
        R.drawable.ic_tab_journal, R.drawable.ic_tab_calendar, R.drawable.ic_tab_reflect,
        R.drawable.ic_tab_insights, R.drawable.ic_tab_settings
    )

    init {
        // Flutter already reserves the gesture or system navigation inset.
        bar.setOnApplyWindowInsetsListener { _, insets -> insets }
        bar.labelVisibilityMode = NavigationBarView.LABEL_VISIBILITY_LABELED
        bar.isItemHorizontalTranslationEnabled = false
        bar.elevation = 0f
        icons.forEachIndexed { index, icon ->
            bar.menu.add(0, index + 1, index, "").setIcon(icon)
        }
        update(config)
        bar.setOnItemSelectedListener { item ->
            channel.invokeMethod("select", item.itemId - 1)
            true
        }
        channel.setMethodCallHandler { call, result ->
            if (call.method == "update") {
                update(call.arguments as Map<*, *>)
                result.success(null)
            } else result.notImplemented()
        }
    }

    private fun update(config: Map<*, *>) {
        fun color(key: String) = (config[key] as Number).toInt()
        val labels = config["labels"] as List<*>
        val palette = ColorStateList(
            arrayOf(intArrayOf(android.R.attr.state_checked), intArrayOf()),
            intArrayOf(color("ink"), color("muted"))
        )
        // Hairline top divider, matching the app's other separators.
        val hairline = bar.resources.displayMetrics.density.toInt().coerceAtLeast(1)
        bar.background = LayerDrawable(arrayOf(
            ColorDrawable(color("indicator")), ColorDrawable(color("surface"))
        )).apply { setLayerInset(1, 0, hairline, 0, 0) }
        bar.itemTextColor = palette
        bar.itemIconTintList = palette
        bar.itemActiveIndicatorColor = ColorStateList.valueOf(color("indicator"))
        labels.forEachIndexed { index, label ->
            val item = bar.menu.getItem(index)
            item.title = label as String
        }
        // MenuItem.isChecked updates the view without firing another navigation.
        bar.menu.getItem(config["index"] as Int).isChecked = true
    }

    override fun getView(): View = bar
    override fun dispose() {
        bar.setOnItemSelectedListener(null)
        channel.setMethodCallHandler(null)
    }
}
