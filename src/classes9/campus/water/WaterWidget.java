package campus.water;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.res.Resources;
import android.net.Uri;
import android.os.Bundle;
import android.widget.RemoteViews;
import com.ilife.lib.common.app.App;
import com.ilife.lib.common.app.a;
import com.ilife.lib.coremodel.data.bean.DeviceInfo;
import com.ilife.lib.coremodel.data.bean.DeviceModelInfo;
import com.ilife.lib.coremodel.data.bean.DevicePropertyInfo;
import com.ilife.lib.coremodel.data.bean.MasterData;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;

public final class WaterWidget extends AppWidgetProvider {
    private static final String PREF_CACHE = "water_widget_cache";

    private static final int LAYOUT_4X2 = 0x7f0c0595;
    private static final int ID_SCAN = 0x7f0914a8;
    private static final int ID_SCAN_ICON = 0x7f0914bb;
    private static final int ID_SCAN_LABEL = 0x7f0914bc;
    private static final int ID_FIRST = 0x7f0914a9;
    private static final int ID_FIRST_NAME = 0x7f0914ab;
    private static final int ID_FIRST_NOTE = 0x7f0914ad;
    private static final int ID_SECOND = 0x7f0914aa;
    private static final int ID_SECOND_NAME = 0x7f0914ac;
    private static final int ID_SECOND_NOTE = 0x7f0914ae;
    private static final int ID_THIRD = 0x7f0914cb;
    private static final int ID_THIRD_NAME = 0x7f0914cc;
    private static final int ID_THIRD_NOTE = 0x7f0914cd;

    public static int resId(Context context, String name, String defType, int fallbackId) {
        try {
            Resources res = context.getResources();
            String resPkg = null;
            try {
                resPkg = res.getResourcePackageName(LAYOUT_4X2);
            } catch (Exception ignored) {
            }
            if (resPkg != null && !resPkg.isEmpty()) {
                int id = res.getIdentifier(name, defType, resPkg);
                if (id != 0) {
                    return id;
                }
            }
            String appPkg = context.getPackageName();
            if (appPkg != null && !appPkg.equals(resPkg)) {
                int id = res.getIdentifier(name, defType, appPkg);
                if (id != 0) {
                    return id;
                }
            }
        } catch (Exception ignored) {
        }
        return fallbackId;
    }

    public static void bind(Context context, RemoteViews remoteViews, int viewId, String action, String deviceId) {
        if (viewId == 0) {
            return;
        }
        Intent intent = new Intent(context, (Class<?>) Quick.class);
        intent.setAction(action);
        intent.setData(Uri.parse("water://widget/" + action + "/" + (deviceId != null ? Uri.encode(deviceId) : String.valueOf(viewId))));
        if (deviceId != null) {
            intent.putExtra("water_id", deviceId);
        }
        remoteViews.setOnClickPendingIntent(viewId, PendingIntent.getActivity(context, viewId, intent, 201326592));
    }

    public static String statusLabel(DeviceInfo info) {
        if (info == null) {
            return "在线";
        }
        int netStatus = info.getStatus();
        int ntype = info.getNtype();
        if (netStatus == 0) {
            if (ntype == 3 || ntype == 10) {
                return "蓝牙";
            }
            return "离线";
        }
        DevicePropertyInfo gene = info.getGene();
        if (gene != null) {
            int gs = gene.getStatus();
            if (gs == 99) {
                return "在线";
            }
            if (gs == 98) {
                return "禁用";
            }
            return "运行中";
        }
        return "在线";
    }

    public static int statusColor(String label) {
        if ("在线".equals(label)) {
            return 0xFF04875E;
        }
        if ("蓝牙".equals(label)) {
            return 0xFF1565C8;
        }
        if ("运行中".equals(label) || "启动中".equals(label)) {
            return 0xFFC76600;
        }
        if ("禁用".equals(label)) {
            return 0xFFC4373D;
        }
        return 0xFF6B7F96;
    }

    public static boolean hasFavorite(Context context, String deviceId) {
        if (deviceId == null || deviceId.isEmpty()) {
            return false;
        }
        try {
            ArrayList live = items(context);
            for (int i = 0; i < live.size(); i++) {
                DeviceInfo info = (DeviceInfo) live.get(i);
                if (deviceId.equals(info.getId())) {
                    return true;
                }
            }
            SharedPreferences sp = context.getSharedPreferences(PREF_CACHE, 0);
            int count = sp.getInt("count", 0);
            for (int i = 0; i < count && i < 3; i++) {
                if (deviceId.equals(sp.getString("id_" + i, null))) {
                    return true;
                }
            }
        } catch (Exception ignored) {
        }
        return false;
    }

    // Each slot = {id, name, statusLabel}
    public static ArrayList<String[]> favoriteSlots(Context context, boolean allowFavorites, boolean authoritative) {
        ArrayList<String[]> result = new ArrayList<String[]>();
        try {
            SharedPreferences sp = context.getSharedPreferences(PREF_CACHE, 0);
            if (!allowFavorites) {
                sp.edit().clear().apply();
                return result;
            }
            ArrayList live = items(context);
            if (live.size() > 0) {
                SharedPreferences.Editor ed = sp.edit().clear();
                ed.putInt("count", live.size());
                for (int i = 0; i < live.size(); i++) {
                    DeviceInfo info = (DeviceInfo) live.get(i);
                    String id = info.getId();
                    String name = info.getName();
                    String st = statusLabel(info);
                    ed.putString("id_" + i, id);
                    ed.putString("name_" + i, name);
                    ed.putString("status_" + i, st);
                    result.add(new String[]{id, name, st});
                }
                ed.apply();
                return result;
            }
            if (authoritative) {
                sp.edit().clear().apply();
                return result;
            }
            if (isLoggedIn(context)) {
                int count = sp.getInt("count", 0);
                if (count > 3) {
                    count = 3;
                }
                for (int i = 0; i < count; i++) {
                    String id = sp.getString("id_" + i, null);
                    String name = sp.getString("name_" + i, null);
                    String st = sp.getString("status_" + i, "在线");
                    if (id != null && !id.isEmpty() && name != null && !name.isEmpty()) {
                        result.add(new String[]{id, name, st});
                    }
                }
            }
        } catch (Exception ignored) {
        }
        return result;
    }

    public static boolean isLoggedIn(Context context) {
        try {
            Context appCtx = context.getApplicationContext();
            return (appCtx instanceof App) && ((App) appCtx).s();
        } catch (Exception e) {
            return false;
        }
    }

    private static void bindSlot(
            Context context, RemoteViews rv,
            int containerId, int nameId, int noteId,
            int slotIndex, boolean loggedIn, String[] slot) {
        if (containerId == 0 || nameId == 0) {
            return;
        }
        if (slot != null) {
            String id = slot[0];
            String name = slot[1];
            String st = slot.length > 2 && slot[2] != null ? slot[2] : "在线";
            bind(context, rv, containerId, "details", id);
            bind(context, rv, nameId, "details", id);
            rv.setTextViewText(nameId, name);
            rv.setTextColor(nameId, 0xFF102B4B);
            if (noteId != 0) {
                bind(context, rv, noteId, "details", id);
                rv.setTextViewText(noteId, "● " + st + " ›");
                rv.setTextColor(noteId, statusColor(st));
            }
        } else {
            bind(context, rv, containerId, "home", null);
            bind(context, rv, nameId, "home", null);
            if (!loggedIn && slotIndex == 0) {
                rv.setTextViewText(nameId, "点击登录");
                rv.setTextColor(nameId, 0xFF1560C9);
                if (noteId != 0) {
                    bind(context, rv, noteId, "home", null);
                    rv.setTextViewText(noteId, "同步设备 ›");
                    rv.setTextColor(noteId, 0xFF1B66C4);
                }
            } else {
                rv.setTextViewText(nameId, "待收藏设备");
                rv.setTextColor(nameId, 0xFF5D7490);
                if (noteId != 0) {
                    bind(context, rv, noteId, "home", null);
                    rv.setTextViewText(noteId, "去添加 ›");
                    rv.setTextColor(noteId, 0xFF7B90A8);
                }
            }
        }
    }

    public static void display(Context context, boolean allowFavorites) {
        display(context, allowFavorites, false);
    }

    public static void display(Context context, boolean allowFavorites, boolean authoritative) {
        ArrayList<String[]> slots = favoriteSlots(context, allowFavorites, authoritative);
        boolean loggedIn = allowFavorites && isLoggedIn(context);
        try {
            AppWidgetManager appWidgetManager = AppWidgetManager.getInstance(context);
            if (appWidgetManager != null) {
                ComponentName componentName = new ComponentName(context, (Class<?>) WaterWidget.class);
                int[] appWidgetIds = appWidgetManager.getAppWidgetIds(componentName);
                if (appWidgetIds != null && appWidgetIds.length > 0) {
                    String pkg = context.getPackageName();
                    int layoutId = resId(context, "water_widget", "layout", LAYOUT_4X2);
                    RemoteViews remoteViews = new RemoteViews(pkg, layoutId);

                    // Top-left: Scan
                    bind(context, remoteViews, ID_SCAN, "scan", null);
                    bind(context, remoteViews, ID_SCAN_ICON, "scan", null);
                    bind(context, remoteViews, ID_SCAN_LABEL, "scan", null);

                    // 3 Real favorite devices
                    int thirdId = resId(context, "water_third", "id", ID_THIRD);
                    int thirdNameId = resId(context, "water_thirdname", "id", ID_THIRD_NAME);
                    int thirdNoteId = resId(context, "water_thirdnote", "id", ID_THIRD_NOTE);

                    bindSlot(context, remoteViews, ID_FIRST, ID_FIRST_NAME, ID_FIRST_NOTE, 0, loggedIn,
                            slots.size() > 0 ? slots.get(0) : null);
                    bindSlot(context, remoteViews, ID_SECOND, ID_SECOND_NAME, ID_SECOND_NOTE, 1, loggedIn,
                            slots.size() > 1 ? slots.get(1) : null);
                    bindSlot(context, remoteViews, thirdId, thirdNameId, thirdNoteId, 2, loggedIn,
                            slots.size() > 2 ? slots.get(2) : null);

                    appWidgetManager.updateAppWidget(appWidgetIds, remoteViews);
                }
            }
        } catch (Exception ignored) {
        }
        WaterWidgetSmall.displayWithSlots(context, slots, loggedIn);
    }

    private static List loadRawFavorites(Context context) {
        List list = null;
        try {
            Context appCtx = context.getApplicationContext();
            if (appCtx instanceof App) {
                App app = (App) appCtx;
                if (!app.s()) {
                    return null;
                }
                try {
                    list = app.j();
                } catch (Exception ignored) {
                }
                if (list == null || list.isEmpty()) {
                    try {
                        MasterData md = a.a.b();
                        if (md != null) {
                            List favos = md.getFavos();
                            if (favos != null && !favos.isEmpty()) {
                                ArrayList<DeviceInfo> sorted = new ArrayList<DeviceInfo>();
                                for (Object o : favos) {
                                    if (o instanceof DeviceInfo) {
                                        sorted.add((DeviceInfo) o);
                                    }
                                }
                                Collections.sort(sorted, new Comparator<DeviceInfo>() {
                                    @Override
                                    public int compare(DeviceInfo d1, DeviceInfo d2) {
                                        int s1 = d1 != null ? d1.getStatus() : 0;
                                        int s2 = d2 != null ? d2.getStatus() : 0;
                                        if (s2 != s1) {
                                            return s2 - s1;
                                        }
                                        int g1 = (d1 != null && d1.getGene() != null) ? d1.getGene().getStatus() : 0;
                                        int g2 = (d2 != null && d2.getGene() != null) ? d2.getGene().getStatus() : 0;
                                        return g2 - g1;
                                    }
                                });
                                list = sorted;
                            }
                        }
                    } catch (Exception ignored) {
                    }
                }
            }
        } catch (Exception ignored) {
        }
        return list;
    }

    public static ArrayList items(Context context) {
        ArrayList arrayList = new ArrayList();
        ArrayList fallback = new ArrayList();
        try {
            if (Flow.consent()) {
                List listJ = loadRawFavorites(context);
                if (listJ != null) {
                    for (Object obj : listJ) {
                        if (obj instanceof DeviceInfo) {
                            DeviceInfo deviceInfo = (DeviceInfo) obj;
                            String id = deviceInfo.getId();
                            String name = deviceInfo.getName();
                            if (id == null || id.isEmpty() || name == null || name.isEmpty()) {
                                continue;
                            }
                            DeviceModelInfo bm = deviceInfo.getBm();
                            int dtype = bm != null ? bm.getDtype() : -1;
                            if (dtype == 5 || dtype == 8) {
                                arrayList.add(deviceInfo);
                                if (arrayList.size() == 3) {
                                    return arrayList;
                                }
                            } else if (fallback.size() < 3) {
                                fallback.add(deviceInfo);
                            }
                        }
                    }
                    for (int i = 0; i < fallback.size() && arrayList.size() < 3; i++) {
                        arrayList.add(fallback.get(i));
                    }
                }
            }
        } catch (Exception ignored) {
        }
        return arrayList;
    }

    @Override
    public void onUpdate(Context context, AppWidgetManager appWidgetManager, int[] iArr) {
        display(context, true, false);
    }

    @Override
    public void onEnabled(Context context) {
        super.onEnabled(context);
        display(context, true, false);
    }

    @Override
    public void onAppWidgetOptionsChanged(Context context, AppWidgetManager appWidgetManager, int appWidgetId, Bundle newOptions) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions);
        display(context, true, false);
    }
}
