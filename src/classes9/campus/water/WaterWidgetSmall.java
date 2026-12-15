package campus.water;

import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.ComponentName;
import android.content.Context;
import android.os.Bundle;
import android.widget.RemoteViews;
import java.util.ArrayList;

public final class WaterWidgetSmall extends AppWidgetProvider {
    private static final int LAYOUT_4X1 = 0x7f0c0597;
    private static final int ID_DEV1 = 0x7f0914c2;
    private static final int ID_DEV2 = 0x7f0914c3;
    private static final int ID_DEV3 = 0x7f0914c4;
    private static final int ID_NAME1 = 0x7f0914c5;
    private static final int ID_NAME2 = 0x7f0914c6;
    private static final int ID_NAME3 = 0x7f0914c7;
    private static final int ID_STATUS1 = 0x7f0914c8;
    private static final int ID_STATUS2 = 0x7f0914c9;
    private static final int ID_STATUS3 = 0x7f0914ca;

    public static void display(Context context, boolean allowFavorites) {
        ArrayList<String[]> slots = WaterWidget.favoriteSlots(context, allowFavorites, false);
        boolean loggedIn = allowFavorites && WaterWidget.isLoggedIn(context);
        displayWithSlots(context, slots, loggedIn);
    }

    public static void displayWithSlots(Context context, ArrayList<String[]> slots, boolean loggedIn) {
        try {
            AppWidgetManager appWidgetManager = AppWidgetManager.getInstance(context);
            if (appWidgetManager == null) {
                return;
            }
            ComponentName componentName = new ComponentName(context, (Class<?>) WaterWidgetSmall.class);
            int[] appWidgetIds = appWidgetManager.getAppWidgetIds(componentName);
            if (appWidgetIds == null || appWidgetIds.length == 0) {
                return;
            }
            String pkg = context.getPackageName();
            int layoutId = WaterWidget.resId(context, "water_widget_4x1", "layout", LAYOUT_4X1);
            int dev1 = WaterWidget.resId(context, "water_s_dev1", "id", ID_DEV1);
            int name1 = WaterWidget.resId(context, "water_s_name1", "id", ID_NAME1);
            int st1 = WaterWidget.resId(context, "water_s_status1", "id", ID_STATUS1);
            int dev2 = WaterWidget.resId(context, "water_s_dev2", "id", ID_DEV2);
            int name2 = WaterWidget.resId(context, "water_s_name2", "id", ID_NAME2);
            int st2 = WaterWidget.resId(context, "water_s_status2", "id", ID_STATUS2);
            int dev3 = WaterWidget.resId(context, "water_s_dev3", "id", ID_DEV3);
            int name3 = WaterWidget.resId(context, "water_s_name3", "id", ID_NAME3);
            int st3 = WaterWidget.resId(context, "water_s_status3", "id", ID_STATUS3);
            if (layoutId == 0 || dev1 == 0 || name1 == 0 || dev2 == 0 || name2 == 0 || dev3 == 0 || name3 == 0) {
                return;
            }
            RemoteViews rv = new RemoteViews(pkg, layoutId);
            bindSmallSlot(context, rv, dev1, name1, st1, 0, loggedIn, slots != null && slots.size() > 0 ? slots.get(0) : null);
            bindSmallSlot(context, rv, dev2, name2, st2, 1, loggedIn, slots != null && slots.size() > 1 ? slots.get(1) : null);
            bindSmallSlot(context, rv, dev3, name3, st3, 2, loggedIn, slots != null && slots.size() > 2 ? slots.get(2) : null);
            appWidgetManager.updateAppWidget(appWidgetIds, rv);
        } catch (Exception ignored) {
        }
    }

    private static void bindSmallSlot(
            Context context, RemoteViews rv,
            int containerId, int nameId, int statusId,
            int slotIndex, boolean loggedIn, String[] slot) {
        if (slot != null) {
            String id = slot[0];
            String name = slot[1];
            String st = slot.length > 2 && slot[2] != null ? slot[2] : "在线";
            WaterWidget.bind(context, rv, containerId, "details", id);
            WaterWidget.bind(context, rv, nameId, "details", id);
            rv.setTextViewText(nameId, name);
            rv.setTextColor(nameId, 0xFF102B4B);
            if (statusId != 0) {
                WaterWidget.bind(context, rv, statusId, "details", id);
                rv.setTextViewText(statusId, "● " + st);
                rv.setTextColor(statusId, WaterWidget.statusColor(st));
            }
        } else {
            WaterWidget.bind(context, rv, containerId, "home", null);
            WaterWidget.bind(context, rv, nameId, "home", null);
            if (!loggedIn && slotIndex == 0) {
                rv.setTextViewText(nameId, "点击登录");
                rv.setTextColor(nameId, 0xFF1560C9);
                if (statusId != 0) {
                    WaterWidget.bind(context, rv, statusId, "home", null);
                    rv.setTextViewText(statusId, "同步设备");
                    rv.setTextColor(statusId, 0xFF1B66C4);
                }
            } else {
                rv.setTextViewText(nameId, "待收藏");
                rv.setTextColor(nameId, 0xFF5D7490);
                if (statusId != 0) {
                    WaterWidget.bind(context, rv, statusId, "home", null);
                    rv.setTextViewText(statusId, "去添加");
                    rv.setTextColor(statusId, 0xFF7B90A8);
                }
            }
        }
    }

    @Override
    public void onUpdate(Context context, AppWidgetManager appWidgetManager, int[] appWidgetIds) {
        display(context, true);
    }

    @Override
    public void onEnabled(Context context) {
        super.onEnabled(context);
        display(context, true);
    }

    @Override
    public void onAppWidgetOptionsChanged(Context context, AppWidgetManager appWidgetManager, int appWidgetId, Bundle newOptions) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions);
        display(context, true);
    }
}
