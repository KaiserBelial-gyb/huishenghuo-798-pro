package campus.water;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.widget.Toast;
import com.cloudora.android.MainActivity;
import com.ilife.lib.common.app.App;
import com.ilife.lib.common.view.activity.SplashActivity;
import com.ilife.module.device.view.activity.AddDeviceActivity;
import com.ilife.module.device.view.activity.NavDeviceActivity;

public final class Quick extends Activity {
    @Override
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        try {
            Intent intent = getIntent();
            String action = intent != null ? intent.getAction() : null;
            if ("tap".equals(action)) {
                startActivity(new Intent(this, (Class<?>) Reader.class));
                finish();
                return;
            }
            App app = (App) getApplicationContext();
            if (!Flow.consent() || !app.s()) {
                startActivity(new Intent(this, (Class<?>) SplashActivity.class));
                finish();
                return;
            }
            if ("details".equals(action)) {
                String deviceId = intent.getStringExtra("water_id");
                if (deviceId != null && !deviceId.isEmpty() && WaterWidget.hasFavorite(this, deviceId)) {
                    Intent nav = new Intent(this, (Class<?>) NavDeviceActivity.class);
                    nav.setData(Uri.parse("ilife798s://i/device/nav?id=".concat(Uri.encode(deviceId))));
                    startActivity(nav);
                    finish();
                    return;
                }
                WaterApp.next = 1;
            } else if ("manual".equals(action)) {
                startActivity(new Intent(this, (Class<?>) AddDeviceActivity.class));
                finish();
                return;
            } else if ("scan".equals(action)) {
                WaterApp.next = 2;
            } else {
                WaterApp.next = 1;
            }
            Intent main = new Intent(this, (Class<?>) MainActivity.class);
            main.addFlags(603979776);
            startActivity(main);
            finish();
        } catch (Exception e) {
            WaterApp.next = 0;
            Toast.makeText(this, "请先打开惠生活798 Pro", 0).show();
            finish();
        }
    }
}
