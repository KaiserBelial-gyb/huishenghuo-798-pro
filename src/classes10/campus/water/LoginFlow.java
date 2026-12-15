package campus.water;

import android.content.Context;
import android.net.ConnectivityManager;
import android.net.NetworkInfo;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import android.view.View;
import android.view.ViewGroup;
import android.widget.CheckBox;
import android.widget.FrameLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import com.alipay.sdk.app.AuthTask;
import com.ilife.lib.coremodel.data.bean.LoginData;
import com.ilife.module.login.view.activity.LoginActivity;
import java.lang.ref.WeakReference;

public final class LoginFlow {
    private static final int AGREE = 2131298864;
    private static final int ALI = 2131299139;
    private static final int FORM = 2131298897;
    private static final int MESSAGE = 2131301560;
    private static final int PHONE = 2131299569;
    private static final int POSTING = 3;
    private static final String RETRY = "登录已中断，请重试";
    private static final String SAVED = "water.auth.request";
    private static final int SWITCH = 2131299633;
    private static final int SWITCH_ALI = 2131299440;
    private static final int WAIT_NET = 2;
    private static long deadline;
    private static boolean resumed;
    private static boolean sendingCode;
    private static String waitingCode;
    private static Thread worker;
    private static final Handler ui = new Handler(Looper.getMainLooper());
    private static WeakReference<LoginActivity> current = new WeakReference<LoginActivity>(null);
    private static final int READY = 0;
    private static int phase = READY;
    private static final int SDK = 1;
    private static int ticket = SDK;
    private static final String HELP = "";
    private static String message = HELP;
    private static final Runnable tick = new Runnable() {
        @Override
        public void run() {
            LoginFlow.pulse();
        }
    };

    private static boolean alive(LoginActivity loginActivity) {
        return loginActivity != null && current.get() == loginActivity && !loginActivity.isFinishing();
    }

    private static void control(LoginActivity loginActivity, int i, boolean z) {
        View viewFindViewById = loginActivity.findViewById(i);
        if (viewFindViewById != null) {
            viewFindViewById.setEnabled(z);
            viewFindViewById.setAlpha(z ? 1.0f : 0.6f);
        }
    }

    private static void render() {
        LoginActivity loginActivity = current.get();
        if (alive(loginActivity)) {
            TextView textView = (TextView) loginActivity.findViewById(MESSAGE);
            if (textView != null) {
                boolean hasMsg = message != null && !message.isEmpty();
                textView.setText(hasMsg ? message : "");
                textView.setVisibility(hasMsg ? View.VISIBLE : View.GONE);
            }
            control(loginActivity, ALI, phase == READY);
            control(loginActivity, PHONE, phase == READY);
            control(loginActivity, SWITCH, phase != POSTING);
            control(loginActivity, SWITCH_ALI, phase != POSTING);
            control(loginActivity, AGREE, phase == READY);
        }
    }

    private static boolean online(Context context) {
        try {
            ConnectivityManager connectivityManager = (ConnectivityManager) context.getSystemService("connectivity");
            if (connectivityManager == null) {
                return true;
            }
            NetworkInfo activeNetworkInfo = connectivityManager.getActiveNetworkInfo();
            return activeNetworkInfo != null && activeNetworkInfo.isConnected();
        } catch (RuntimeException e) {
            return true;
        }
    }

    private static void reset(String str) {
        int i = phase;
        phase = READY;
        ticket += SDK;
        waitingCode = null;
        sendingCode = false;
        ui.removeCallbacks(tick);
        Thread thread = worker;
        worker = null;
        if (thread != null && thread.isAlive()) {
            thread.interrupt();
        }
        LoginActivity loginActivity = current.get();
        if (i == POSTING && loginActivity != null) {
            loginActivity.cancelLogin();
        }
        message = str;
        render();
    }

    private static void scroll(LoginActivity loginActivity) {
        View viewFindViewById = loginActivity.findViewById(FORM);
        if (viewFindViewById == null || !(viewFindViewById.getParent() instanceof ViewGroup)) {
            return;
        }
        ViewGroup viewGroup = (ViewGroup) viewFindViewById.getParent();
        if (!(viewGroup.getParent() instanceof FrameLayout) || (viewGroup.getParent() instanceof ScrollView)) {
            return;
        }
        ViewGroup viewGroup2 = (ViewGroup) viewGroup.getParent();
        ViewGroup.LayoutParams layoutParams = viewGroup.getLayoutParams();
        int iIndexOfChild = viewGroup2.indexOfChild(viewGroup);
        ScrollView scrollView = new ScrollView(loginActivity);
        scrollView.setFillViewport(true);
        scrollView.setVerticalScrollBarEnabled(false);
        viewGroup2.removeView(viewGroup);
        scrollView.addView(viewGroup, new FrameLayout.LayoutParams(-1, -2));
        viewGroup2.addView(scrollView, iIndexOfChild, layoutParams);
    }

    public static void create(LoginActivity loginActivity, Bundle bundle) {
        int i = bundle == null ? READY : bundle.getInt(SAVED, READY);
        boolean keep = i != 0 && i == ticket && (phase == SDK || phase == WAIT_NET);
        if (!keep) {
            reset(i != 0 ? RETRY : HELP);
        }
        current = new WeakReference<LoginActivity>(loginActivity);
        resumed = false;
        scroll(loginActivity);
        render();
    }

    public static void save(LoginActivity loginActivity, Bundle bundle) {
        if (!alive(loginActivity) || phase == READY) {
            return;
        }
        bundle.putInt(SAVED, ticket);
    }

    public static void resume(LoginActivity loginActivity) {
        if (alive(loginActivity)) {
            resumed = true;
            render();
            pulse();
        }
    }

    public static void pause(LoginActivity loginActivity) {
        if (current.get() == loginActivity) {
            resumed = false;
        }
    }

    public static void destroy(LoginActivity loginActivity) {
        if (current.get() != loginActivity) {
            return;
        }
        resumed = false;
        if (loginActivity.isFinishing() || phase == POSTING || phase == READY) {
            reset(HELP);
        }
        current.clear();
    }

    public static void phone(LoginActivity loginActivity) {
        if (!alive(loginActivity) || phase == POSTING) {
            return;
        }
        reset(HELP);
    }

    public static void ali(LoginActivity loginActivity) {
        if (!alive(loginActivity) || phase != READY) {
            return;
        }
        message = HELP;
        render();
    }

    private static void pulse() {
        ui.removeCallbacks(tick);
        if (phase == READY) {
            return;
        }
        long jElapsedRealtime = deadline - SystemClock.elapsedRealtime();
        if (jElapsedRealtime <= 0) {
            if (phase != POSTING) {
                if (phase != WAIT_NET) {
                    reset("等待支付宝返回超时，请重试");
                    return;
                } else {
                    reset("网络未就绪，请重试");
                    return;
                }
            }
            reset("登录超时，请重试");
            return;
        }
        LoginActivity loginActivity = current.get();
        if (phase == WAIT_NET && resumed && alive(loginActivity)) {
            if (online(loginActivity)) {
                CheckBox checkBox = (CheckBox) loginActivity.findViewById(AGREE);
                if (checkBox == null || !checkBox.isChecked()) {
                    reset("请先同意协议");
                    return;
                }
                String str = waitingCode;
                waitingCode = null;
                sendingCode = true;
                try {
                    try {
                        loginActivity.g0(str);
                    } catch (RuntimeException e) {
                        reset(RETRY);
                    }
                    return;
                } finally {
                    sendingCode = false;
                }
            }
            message = "等待网络恢复...";
            render();
        }
        ui.postDelayed(tick, Math.min(jElapsedRealtime, phase == WAIT_NET ? 600L : 2000L));
    }

    public static void authorize(final LoginActivity loginActivity, final String str) {
        if (!alive(loginActivity) || phase != READY) {
            return;
        }
        if (!online(loginActivity)) {
            reset("当前无网络连接");
            return;
        }
        final int i = ticket + SDK;
        ticket = i;
        phase = SDK;
        deadline = SystemClock.elapsedRealtime() + 90000L;
        message = "等待支付宝授权...";
        render();
        pulse();
        worker = new Thread(new Runnable() {
            @Override
            public void run() {
                AuthReply tmp;
                try {
                    tmp = AuthReply.read(new AuthTask(loginActivity).authV2(str, false));
                } catch (Exception e) {
                    tmp = AuthReply.error("支付宝授权未完成，请重试");
                } catch (LinkageError e2) {
                    tmp = AuthReply.error("支付宝授权不可用，请使用手机登录");
                }
                final AuthReply reply = tmp;
                LoginFlow.ui.post(new Runnable() {
                    @Override
                    public void run() {
                        LoginFlow.received(i, reply);
                    }
                });
            }
        }, "WaterAuth");
        worker.start();
    }

    private static void received(int i, AuthReply authReply) {
        if (i != ticket || phase != SDK) {
            return;
        }
        worker = null;
        if (SystemClock.elapsedRealtime() >= deadline) {
            pulse();
            return;
        }
        if (authReply.code == null) {
            reset(authReply.hint);
            return;
        }
        waitingCode = authReply.code;
        phase = WAIT_NET;
        deadline = SystemClock.elapsedRealtime() + 30000L;
        message = "授权完成，正在登录...";
        render();
        pulse();
    }

    public static boolean begin(LoginActivity loginActivity) {
        if (!alive(loginActivity) || (phase != READY && (phase != WAIT_NET || !sendingCode))) {
            return false;
        }
        if (!sendingCode && !online(loginActivity)) {
            reset("请联网后重试");
            return false;
        }
        ticket += SDK;
        phase = POSTING;
        deadline = SystemClock.elapsedRealtime() + 40000L;
        message = sendingCode ? "正在登录..." : "正在验证...";
        render();
        pulse();
        return true;
    }

    public static int requestId(LoginActivity loginActivity) {
        return (alive(loginActivity) && phase == POSTING) ? ticket : READY;
    }

    public static boolean accept(LoginActivity loginActivity, int i) {
        if (i == 0 || i != requestId(loginActivity)) {
            return false;
        }
        if (SystemClock.elapsedRealtime() >= deadline) {
            pulse();
            return false;
        }
        return true;
    }

    public static boolean valid(LoginData loginData) {
        String token;
        return loginData != null
                && loginData.getAl() != null
                && (token = loginData.getAl().getToken()) != null
                && !token.trim().isEmpty()
                && !"null".equalsIgnoreCase(token.trim());
    }

    public static void done(LoginActivity loginActivity, boolean z) {
        if (!alive(loginActivity) || phase != POSTING) {
            return;
        }
        phase = READY;
        reset(z ? "登录成功" : "登录信息无效，请重试");
    }

    public static void failed(LoginActivity loginActivity) {
        if (!alive(loginActivity) || phase != POSTING) {
            return;
        }
        phase = READY;
        reset(online(loginActivity) ? "登录失败，请重试" : "网络已断开");
    }
}
