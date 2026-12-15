package campus.water;

import android.app.Activity;
import android.content.Intent;
import android.nfc.NfcAdapter;
import android.nfc.Tag;
import android.os.Bundle;
import android.view.View;
import android.view.animation.AlphaAnimation;
import android.view.animation.Animation;
import android.view.animation.AnimationSet;
import android.view.animation.ScaleAnimation;
import android.widget.TextView;
import android.widget.Toast;

public final class Reader extends Activity implements NfcAdapter.ReaderCallback, Runnable, View.OnClickListener {
    private volatile boolean active;
    private volatile String pending;

    private void startOrbPulse() {
        try {
            View ring = LiquidGlass.findByName(this, "water_ring");
            if (ring == null) {
                return;
            }
            ScaleAnimation scale = new ScaleAnimation(
                    0.96f, 1.07f, 0.96f, 1.07f,
                    Animation.RELATIVE_TO_SELF, 0.5f,
                    Animation.RELATIVE_TO_SELF, 0.5f);
            scale.setDuration(1700L);
            scale.setRepeatMode(Animation.REVERSE);
            scale.setRepeatCount(Animation.INFINITE);
            AlphaAnimation alpha = new AlphaAnimation(0.55f, 1.0f);
            alpha.setDuration(1700L);
            alpha.setRepeatMode(Animation.REVERSE);
            alpha.setRepeatCount(Animation.INFINITE);
            AnimationSet set = new AnimationSet(true);
            set.addAnimation(scale);
            set.addAnimation(alpha);
            ring.startAnimation(set);
        } catch (Throwable ignored) {
        }
    }

    @Override
    public void onClick(View view) {
        try {
            int id = view.getId();
            if (id == 2131301557) {
                Flow.defaults(this);
            } else if (id == 2131301554) {
                startActivity(new Intent("android.settings.NFC_SETTINGS"));
            } else {
                finish();
            }
        } catch (Exception e) {
            Toast.makeText(this, "请在系统设置中开启 NFC", 0).show();
        }
    }

    @Override
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(2131494294);
        LiquidGlass.apply(this);
        View settings = findViewById(2131301554);
        if (settings != null) {
            settings.setOnClickListener(this);
        }
        View defaults = findViewById(2131301557);
        if (defaults != null) {
            defaults.setOnClickListener(this);
        }
        View close = findViewById(2131301556);
        if (close != null) {
            close.setOnClickListener(this);
        }
        startOrbPulse();
    }

    @Override
    public void onPause() {
        this.active = false;
        this.pending = null;
        super.onPause();
        try {
            NfcAdapter defaultAdapter = NfcAdapter.getDefaultAdapter(this);
            if (defaultAdapter != null) {
                defaultAdapter.disableReaderMode(this);
            }
        } catch (Exception e) {
        }
    }

    @Override
    public void onResume() {
        super.onResume();
        try {
            this.active = false;
            this.pending = null;
            findViewById(2131301554).setVisibility(8);
            NfcAdapter defaultAdapter = NfcAdapter.getDefaultAdapter(this);
            if (defaultAdapter == null) {
                ((TextView) findViewById(2131301552)).setText("无 NFC 模块");
                ((TextView) findViewById(2131301553)).setText("请返回首页扫码取水");
            } else if (!defaultAdapter.isEnabled()) {
                ((TextView) findViewById(2131301552)).setText("NFC 未开启");
                ((TextView) findViewById(2131301553)).setText("开启后贴近饮水机");
                findViewById(2131301554).setVisibility(0);
            } else {
                this.active = true;
                defaultAdapter.enableReaderMode(this, this, 15, null);
                ((TextView) findViewById(2131301552)).setText("靠近饮水机");
                ((TextView) findViewById(2131301553)).setText("手机背面贴近识别区");
            }
        } catch (Exception e) {
            ((TextView) findViewById(2131301552)).setText("NFC 暂不可用");
            ((TextView) findViewById(2131301553)).setText("请检查设置或返回扫码");
        }
    }

    @Override
    public void onTagDiscovered(Tag tag) {
        if (this.active && this.pending == null) {
            this.pending = Flow.read(tag);
            runOnUiThread(this);
        }
    }

    @Override
    public void run() {
        if (this.active) {
            String str = this.pending;
            if (str == null) {
                ((TextView) findViewById(2131301552)).setText("未识别到设备");
                ((TextView) findViewById(2131301553)).setText("请重新贴近或扫码");
            } else {
                this.active = false;
                Flow.send(this, str);
                finish();
            }
        }
    }
}
