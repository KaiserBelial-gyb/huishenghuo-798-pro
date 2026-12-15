package campus.water;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.view.View;
import android.widget.Toast;
import com.cloudora.android.MainActivity;
import com.ilife.lib.common.app.App;
import com.ilife.lib.coremodel.data.bean.AccountSignData;
import com.ilife.lib.coremodel.data.bean.DeviceInfo;
import com.ilife.lib.coremodel.data.bean.LoginData;
import com.ilife.lib.coremodel.data.bean.UserInfo;
import com.ilife.module.device.view.activity.DeviceCommonDetailActivity;
import fb.p;
import java.lang.ref.WeakReference;
import java.util.List;

public final class WaterApp extends App implements View.OnClickListener, p {
    public static volatile int next;

    private boolean isWidgetSyncPage(Activity activity) {
        if (activity == null) {
            return false;
        }
        if (activity instanceof MainActivity || activity instanceof DeviceCommonDetailActivity) {
            return true;
        }
        String name = activity.getClass().getSimpleName();
        return "DeviceListActivity".equals(name)
                || "DeviceTypeActivity".equals(name)
                || "AddDeviceActivity".equals(name)
                || "NavDeviceActivity".equals(name)
                || "NfcActivity".equals(name);
    }

    public void B(List list) {
        super.B(list);
        WaterWidget.display(this, true, true);
    }

    public void C(LoginData loginData) {
        super.C(loginData);
        WaterSettings.session(this, loginData);
        if (loginData == null) {
            WaterWidget.display(this, false, true);
        } else {
            WaterWidget.display(this, true, false);
        }
    }

    public void J(UserInfo userInfo) {
        if (userInfo != null) {
            String strUid = WaterSettings.uid(this);
            String id = userInfo.getId();
            if (strUid == null || id == null || !strUid.equals(id)) {
                return;
            }
        }
        super.J(userInfo);
    }

    public Object invoke(Object obj, Object obj2) {
        WeakReference weakReference;
        try {
            if (obj instanceof DeviceCommonDetailActivity) {
                WaterSettings.signed(this, (DeviceCommonDetailActivity) obj, (AccountSignData) obj2);
                return null;
            }
            Integer num = (Integer) obj;
            int iIntValue = num.intValue();
            if (iIntValue == 1) {
                return WaterSettings.offer(this, (List) obj2);
            }
            if (iIntValue == 2) {
                WaterSettings.cancel();
                if (WaterSettings.allowed(this, (Activity) obj2)) {
                    return num;
                }
                return null;
            }
            if (iIntValue == 3) {
                WaterSettings.begin(this, (DeviceCommonDetailActivity) obj2, false);
                return null;
            }
            if (iIntValue == 4) {
                WaterSettings.begin(this, (DeviceCommonDetailActivity) obj2, true);
                return null;
            }
            if (iIntValue == 5) {
                WaterSettings.cancel();
                DeviceInfo deviceInfo = (DeviceInfo) obj2;
                if (deviceInfo == null) {
                    return null;
                }
                WaterSettings.mark(this, deviceInfo.getId(), false);
                return null;
            }
            if (iIntValue == 6) {
                WaterSettings.returned((Activity) obj2, true);
                return null;
            }
            if (iIntValue == 7) {
                WaterSettings.returned((Activity) obj2, false);
                return null;
            }
            if (iIntValue != 8 || (weakReference = WaterSettings.waiting) == null || weakReference.get() != obj2) {
                return null;
            }
            WaterSettings.cancel();
            Toast.makeText((Context) this, (CharSequence) "签约未确认，请在用水设置检查支付宝免密", 0).show();
            return num;
        } catch (Exception e) {
            return null;
        }
    }

    public void onActivityPaused(Activity activity) {
        super.onActivityPaused(activity);
        try {
            WaterSettings.lifecycle(this, activity, false);
            if (activity instanceof MainActivity) {
                Flow.foreground(activity, false);
            }
            if (isWidgetSyncPage(activity)) {
                WaterWidget.display(this, true, false);
            }
        } catch (Exception e) {
        }
    }

    public void onActivityResumed(Activity activity) {
        super.onActivityResumed(activity);
        try {
            WaterSettings.lifecycle(this, activity, true);
            LiquidGlass.apply(activity);
            if (isWidgetSyncPage(activity)) {
                WaterWidget.display(this, true, false);
            }
            if (activity instanceof MainActivity) {
                Flow.foreground(activity, true);
                View viewFindViewById = activity.findViewById(2131301551);
                if (viewFindViewById != null) {
                    viewFindViewById.setOnClickListener(this);
                }
                int i = next;
                if (i != 0) {
                    next = 0;
                    View viewFindViewById2 = activity.findViewById(2131299215);
                    if (viewFindViewById2 != null) {
                        viewFindViewById2.performClick();
                        if (2 == i) {
                            ScanOnce scanOnce = new ScanOnce();
                            scanOnce.activity = activity;
                            viewFindViewById2.post(scanOnce);
                        }
                    }
                }
            }
        } catch (Exception e) {
        }
    }

    @Override
    public void onClick(View view) {
        try {
            if (view.getId() == 2131301558) {
                WaterSettings.toggle(this, view);
                return;
            }
            Context context = view.getContext();
            Intent intent = new Intent(context, (Class<?>) Reader.class);
            if (!(context instanceof Activity)) {
                intent.addFlags(268435456);
            }
            context.startActivity(intent);
        } catch (Exception e) {
        }
    }

    public UserInfo r() {
        try {
            UserInfo userInfoR = super.r();
            if (userInfoR == null) {
                return null;
            }
            String strUid = WaterSettings.uid(this);
            String id = userInfoR.getId();
            if (strUid == null || id == null || !strUid.equals(id)) {
                return null;
            }
            return userInfoR;
        } catch (Exception e) {
            return null;
        }
    }
}
