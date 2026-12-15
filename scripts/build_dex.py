import os
import shutil
import subprocess
import zipfile
from pathlib import Path

SCRATCH = Path(os.environ.get("WATER_WORKDIR", str(Path(__file__).resolve().parent.parent / "work")))
JAVAC = os.environ.get("JAVAC", "javac")
JAVA = os.environ.get("JAVA", "java")
ANDROID_JAR = str(SCRATCH / "tools" / "android-33.jar")
APKTOOL_JAR = str(SCRATCH / "tools" / "apktool.jar")
R8_JAR = str(SCRATCH / "tools" / "r8.jar")

STUBS = {
    "fb/p.java": """
package fb;
public interface p {
    Object invoke(Object a, Object b);
}
""",
    "com/ilife/lib/coremodel/data/bean/AccountSignData.java": """
package com.ilife.lib.coremodel.data.bean;
public class AccountSignData {}
""",
    "com/ilife/lib/coremodel/data/bean/DeviceModelInfo.java": """
package com.ilife.lib.coremodel.data.bean;
public class DeviceModelInfo {
    public int getDtype() { return 0; }
}
""",
    "com/ilife/lib/coremodel/data/bean/DevicePropertyInfo.java": """
package com.ilife.lib.coremodel.data.bean;
public class DevicePropertyInfo {
    public int getStatus() { return 0; }
}
""",
    "com/ilife/lib/coremodel/data/bean/DeviceInfo.java": """
package com.ilife.lib.coremodel.data.bean;
public class DeviceInfo {
    public String getId() { return null; }
    public String getName() { return null; }
    public int getStatus() { return 0; }
    public int getNtype() { return 0; }
    public DeviceModelInfo getBm() { return null; }
    public DevicePropertyInfo getGene() { return null; }
}
""",
    "com/ilife/lib/coremodel/data/bean/LoginInfo.java": """
package com.ilife.lib.coremodel.data.bean;
public class LoginInfo {
    public String getToken() { return null; }
}
""",
    "com/ilife/lib/coremodel/data/bean/LoginData.java": """
package com.ilife.lib.coremodel.data.bean;
public class LoginData {
    public LoginInfo getAl() { return null; }
}
""",
    "com/ilife/lib/coremodel/data/bean/UserInfo.java": """
package com.ilife.lib.coremodel.data.bean;
public class UserInfo {
    public String getId() { return null; }
}
""",
    "com/ilife/lib/coremodel/data/bean/MasterData.java": """
package com.ilife.lib.coremodel.data.bean;
import java.util.List;
public class MasterData {
    public List<DeviceInfo> getFavos() { return null; }
}
""",
    "com/ilife/lib/common/app/a.java": """
package com.ilife.lib.common.app;
import com.ilife.lib.coremodel.data.bean.MasterData;
public final class a {
    public static final a a = new a();
    public MasterData b() { return null; }
}
""",
    "com/ilife/lib/common/app/App.java": """
package com.ilife.lib.common.app;
import android.app.Activity;
import android.app.Application;
import com.ilife.lib.coremodel.data.bean.LoginData;
import com.ilife.lib.coremodel.data.bean.UserInfo;
import java.util.List;
public class App extends Application {
    public void B(List list) {}
    public void C(LoginData data) {}
    public void J(UserInfo info) {}
    public UserInfo r() { return null; }
    public boolean s() { return false; }
    public List j() { return null; }
    public void onActivityPaused(Activity a) {}
    public void onActivityResumed(Activity a) {}
}
""",
    "com/cloudora/android/MainActivity.java": """
package com.cloudora.android;
import android.app.Activity;
public class MainActivity extends Activity {
    public void M0() {}
}
""",
    "com/ilife/module/device/view/activity/DeviceCommonDetailActivity.java": """
package com.ilife.module.device.view.activity;
import android.app.Activity;
public class DeviceCommonDetailActivity extends Activity {}
""",
    "com/ilife/module/device/view/activity/AddDeviceActivity.java": """
package com.ilife.module.device.view.activity;
import android.app.Activity;
public class AddDeviceActivity extends Activity {}
""",
    "com/ilife/module/device/view/activity/NavDeviceActivity.java": """
package com.ilife.module.device.view.activity;
import android.app.Activity;
public class NavDeviceActivity extends Activity {}
""",
    "com/ilife/lib/common/view/activity/SplashActivity.java": """
package com.ilife.lib.common.view.activity;
import android.app.Activity;
public class SplashActivity extends Activity {}
""",
    "com/ilife/module/login/view/activity/LoginActivity.java": """
package com.ilife.module.login.view.activity;
import android.app.Activity;
public class LoginActivity extends Activity {
    public void cancelLogin() {}
    public void g0(String code) {}
}
""",
    "com/alipay/sdk/app/AuthTask.java": """
package com.alipay.sdk.app;
import android.app.Activity;
import java.util.Map;
public class AuthTask {
    public AuthTask(Activity a) {}
    public Map<String, String> authV2(String s, boolean b) { return null; }
}
""",
    "campus/water/Flow.java": """
package campus.water;
import android.app.Activity;
import android.nfc.Tag;
public final class Flow {
    public static boolean consent() { return false; }
    public static void foreground(Activity a, boolean b) {}
    public static void defaults(Activity a) {}
    public static String read(Tag t) { return null; }
    public static void send(Activity a, String s) {}
}
""",
    "campus/water/Quick.java": """
package campus.water;
import android.app.Activity;
public final class Quick extends Activity {}
""",
    "campus/water/ScanOnce.java": """
package campus.water;
import android.app.Activity;
public final class ScanOnce implements Runnable {
    public Activity activity;
    public void run() {}
}
""",
    "campus/water/WaterSettings.java": """
package campus.water;
import android.app.Activity;
import android.content.Context;
import android.net.Network;
import android.view.View;
import com.ilife.lib.coremodel.data.bean.AccountSignData;
import com.ilife.lib.coremodel.data.bean.LoginData;
import com.ilife.module.device.view.activity.DeviceCommonDetailActivity;
import java.lang.ref.WeakReference;
import java.util.List;
public final class WaterSettings {
    public static volatile WeakReference waiting;
    public static volatile NetworkWatch watch;
    public static volatile int network;
    public static volatile Network networkOf;
    public static volatile boolean recover;
    public static volatile WeakReference authHost;
    public static volatile long authAt;
    public static volatile long lastRefresh;
    public static void session(WaterApp a, LoginData d) {}
    public static String uid(WaterApp a) { return null; }
    public static void signed(WaterApp a, DeviceCommonDetailActivity d, AccountSignData s) {}
    public static List offer(WaterApp a, List l) { return null; }
    public static void cancel() {}
    public static boolean allowed(WaterApp a, Activity act) { return false; }
    public static void begin(WaterApp a, DeviceCommonDetailActivity d, boolean b) {}
    public static void mark(WaterApp a, String id, boolean b) {}
    public static void returned(Activity act, boolean b) {}
    public static void lifecycle(WaterApp a, Activity act, boolean b) {}
    public static void toggle(WaterApp a, View v) {}
    public static Network active(Context c) { return null; }
    public static int state(Context c, Network n) { return 0; }
}
""",
    "campus/water/AuthReply.java": """
package campus.water;
import java.util.Map;
public final class AuthReply {
    public String code;
    public String hint;
    public static AuthReply read(Map m) { return null; }
    public static AuthReply error(String s) { return null; }
}
""",
    "campus/water/WaterApp.java": """
package campus.water;
import com.ilife.lib.common.app.App;
public final class WaterApp extends App {}
""",
    "campus/water/NetworkWatch.java": """
package campus.water;
public final class NetworkWatch implements Runnable {
    public void run() {}
}
""",
}


def run(cmd):
    print(">>>", " ".join(cmd))
    res = subprocess.run(cmd, capture_output=True)
    out = res.stdout.decode("gbk", errors="replace") if res.stdout else ""
    err = res.stderr.decode("gbk", errors="replace") if res.stderr else ""
    if out.strip():
        print(out.strip())
    if err.strip():
        print(err.strip())
    if res.returncode != 0:
        raise RuntimeError(f"Command failed ({res.returncode}): {' '.join(cmd)}")


def compile_and_dex(src_dir: Path, out_prefix: str, stub_classes: Path):
    cls_dir = SCRATCH / f"build_{out_prefix}_classes"
    dex_dir = SCRATCH / f"build_{out_prefix}_dex"
    shutil.rmtree(cls_dir, ignore_errors=True)
    shutil.rmtree(dex_dir, ignore_errors=True)
    cls_dir.mkdir(parents=True)
    dex_dir.mkdir(parents=True)

    java_files = sorted(str(p) for p in src_dir.rglob("*.java"))
    cp = f"{ANDROID_JAR};{stub_classes}"
    run([JAVAC, "--release", "8", "-encoding", "UTF-8", "-cp", cp, "-d", str(cls_dir)] + java_files)

    class_files = sorted(str(p) for p in cls_dir.rglob("*.class"))
    run([
        JAVA, "-cp", R8_JAR, "com.android.tools.r8.D8",
        "--min-api", "24",
        "--lib", ANDROID_JAR,
        "--output", str(dex_dir),
    ] + class_files)
    return dex_dir / "classes.dex"


def merge_dex(orig_dex: Path, patch_dex: Path, out_dex: Path, replace_prefixes: list, patcher_cls: Path, dummy_zip: Path):
    base_smali = SCRATCH / f"smali_base_{out_dex.stem}"
    patch_smali = SCRATCH / f"smali_patch_{out_dex.stem}"
    shutil.rmtree(base_smali, ignore_errors=True)
    shutil.rmtree(patch_smali, ignore_errors=True)

    cp = f"{APKTOOL_JAR};{patcher_cls}"
    run([JAVA, "-cp", cp, "DexPatcher", "dis", str(dummy_zip), str(orig_dex), str(base_smali)])
    run([JAVA, "-cp", cp, "DexPatcher", "dis", str(dummy_zip), str(patch_dex), str(patch_smali)])

    # Delete old smali files for replaced classes (including their inner classes Foo$*.smali)
    water_base = base_smali / "campus" / "water"
    for smali_file in list(water_base.glob("*.smali")):
        stem = smali_file.stem
        for pref in replace_prefixes:
            if stem == pref or stem.startswith(pref + "$"):
                print(f"Removing old smali: {smali_file.name}")
                smali_file.unlink()
                break

    # Copy all patched smali files into base_smali
    for p in (patch_smali / "campus" / "water").glob("*.smali"):
        dst = water_base / p.name
        print(f"Installing patched smali: {p.name}")
        shutil.copy2(p, dst)

    # Update app brand string inside untouched Flow.smali ("饮水助手" -> "惠生活798纯净版")
    flow_smali = water_base / "Flow.smali"
    if flow_smali.exists():
        ftxt = flow_smali.read_text(encoding="utf-8")
        old_u = r"\u996e\u6c34\u52a9\u624b"
        new_u = r"\u60e0\u751f\u6d3b798 Pro"
        if old_u in ftxt:
            flow_smali.write_text(ftxt.replace(old_u, new_u), encoding="utf-8")
            print("Patched brand name in Flow.smali")

    final_files = sorted(p.name for p in water_base.glob("*.smali"))
    print(f"Final smali set for {out_dex.name}: {final_files}")

    run([JAVA, "-cp", cp, "DexPatcher", "asm", str(base_smali), str(out_dex)])


def main():
    stub_src = SCRATCH / "java_stubs"
    stub_cls = SCRATCH / "build_stubs_classes"
    patcher_cls = SCRATCH / "build_patcher_classes"
    shutil.rmtree(stub_src, ignore_errors=True)
    shutil.rmtree(stub_cls, ignore_errors=True)
    shutil.rmtree(patcher_cls, ignore_errors=True)
    stub_cls.mkdir(parents=True)
    patcher_cls.mkdir(parents=True)

    for rel, code in STUBS.items():
        p = stub_src / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(code.strip() + "\n", encoding="utf-8")

    stub_files = sorted(str(p) for p in stub_src.rglob("*.java"))
    run([JAVAC, "--release", "8", "-encoding", "UTF-8", "-cp", ANDROID_JAR, "-d", str(stub_cls)] + stub_files)
    # Remove temporary WaterApp/NetworkWatch/Quick stub classes so real java_src_c9 classes are used
    for tmp_cls in ["WaterApp.class", "NetworkWatch.class", "Quick.class"]:
        p = stub_cls / "campus" / "water" / tmp_cls
        if p.exists():
            p.unlink()

    # Compile DexPatcher helper
    run([JAVAC, "-encoding", "UTF-8", "-cp", APKTOOL_JAR, "-d", str(patcher_cls), str(SCRATCH / "DexPatcher.java")])

    # Compile & dex classes9 additions/updates and classes10 updates
    c9_patch_dex = compile_and_dex(SCRATCH / "java_src_c9", "c9", stub_cls)
    c10_patch_dex = compile_and_dex(SCRATCH / "java_src_c10", "c10", stub_cls)

    dummy_zip = SCRATCH / "dummy_dex.zip"
    with zipfile.ZipFile(dummy_zip, "w") as zf:
        zf.write(SCRATCH / "extracted_dex" / "classes9.dex", "classes.dex")

    merge_dex(
        orig_dex=SCRATCH / "extracted_dex" / "classes9.dex",
        patch_dex=c9_patch_dex,
        out_dex=SCRATCH / "apk_dec" / "classes9.dex",
        replace_prefixes=["WaterApp", "WaterWidget", "WaterWidgetSmall", "Reader", "NetworkWatch", "LiquidGlass", "Quick"],
        patcher_cls=patcher_cls,
        dummy_zip=dummy_zip,
    )
    merge_dex(
        orig_dex=SCRATCH / "extracted_dex" / "classes10.dex",
        patch_dex=c10_patch_dex,
        out_dex=SCRATCH / "apk_dec" / "classes10.dex",
        replace_prefixes=["LoginFlow"],
        patcher_cls=patcher_cls,
        dummy_zip=dummy_zip,
    )
    print("ALL DEX MERGES SUCCEEDED!")


if __name__ == "__main__":
    main()
