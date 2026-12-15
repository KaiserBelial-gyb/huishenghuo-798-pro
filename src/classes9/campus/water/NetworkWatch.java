package campus.water;

import android.app.Activity;
import android.net.Network;
import android.os.SystemClock;
import android.view.View;
import android.widget.TextView;
import com.cloudora.android.MainActivity;
import com.ilife.module.login.view.activity.LoginActivity;
import java.lang.ref.WeakReference;

public final class NetworkWatch implements Runnable {
    public WeakReference host;

    @Override
    public void run() {
        Object obj;
        View viewFindViewById;
        View view;
        String str;
        try {
            if (WaterSettings.watch != this || (obj = this.host.get()) == null) {
                return;
            }
            Activity activity = (Activity) obj;
            if (activity.isFinishing() || activity.isDestroyed()) {
                return;
            }
            WaterApp waterApp = (WaterApp) activity.getApplicationContext();
            Network networkActive = WaterSettings.active(activity);
            int iState = WaterSettings.state(activity, networkActive);
            int i = WaterSettings.network;
            WaterSettings.network = iState;
            Network network = WaterSettings.networkOf;
            WaterSettings.networkOf = networkActive;
            if (network != null && (networkActive == null || !network.equals(networkActive))) {
                WaterSettings.recover = true;
            }
            if (iState < 3) {
                WaterSettings.recover = true;
            }
            if (activity instanceof LoginActivity) {
                View viewFindViewById2 = activity.findViewById(2131301559);
                if (viewFindViewById2 == null) {
                    return;
                }
                TextView textView = (TextView) viewFindViewById2;
                if (iState == 0) {
                    str = "未联网";
                } else if (iState == 1) {
                    str = "网络连接中";
                } else if (iState == 2) {
                    str = "VPN 检测中";
                } else {
                    str = iState == 3 ? "网络正常" : "VPN 已连接";
                }
                textView.setText(str);
                WeakReference weakReference = WaterSettings.authHost;
                view = textView;
                if (weakReference != null
                        && weakReference.get() == activity
                        && SystemClock.elapsedRealtime() - WaterSettings.authAt >= 12000) {
                    WaterSettings.authHost = null;
                    if (WaterSettings.uid(waterApp) == null) {
                        TextView help = (TextView) activity.findViewById(2131301560);
                        if (help != null) {
                            help.setText("授权超时，请重试或使用手机登录");
                            help.setVisibility(View.VISIBLE);
                        }
                    }
                }
            } else {
                if (!(activity instanceof MainActivity) || (viewFindViewById = activity.findViewById(2131299215)) == null) {
                    return;
                }
                view = viewFindViewById;
                if (WaterSettings.recover && iState >= 3 && iState == i && WaterSettings.uid(waterApp) != null) {
                    long jElapsedRealtime = SystemClock.elapsedRealtime();
                    if (jElapsedRealtime - WaterSettings.lastRefresh >= 15000) {
                        WaterSettings.lastRefresh = jElapsedRealtime;
                        WaterSettings.recover = false;
                        ((MainActivity) activity).M0();
                    }
                }
            }
            view.postDelayed(this, 2400L);
        } catch (Exception e) {
        }
    }
}
