package campus.water;

import android.app.Activity;
import android.content.res.Resources;
import android.graphics.Color;
import android.os.Build;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.view.WindowInsets;
import android.view.WindowInsetsController;
import android.view.animation.DecelerateInterpolator;
import android.view.animation.OvershootInterpolator;

public final class LiquidGlass {
    private static final int TAG_APPLIED = 0x57415452;
    private static final int TAG_PRESS = 0x57415453;
    private static volatile int cachedNavBottom = 0;

    public static void apply(Activity activity) {
        if (activity == null || activity.isFinishing() || activity.isDestroyed()) {
            return;
        }
        try {
            String name = activity.getClass().getName();
            boolean isReader = activity instanceof Reader;
            boolean isMain = "com.cloudora.android.MainActivity".equals(name);
            boolean isAppPage = isReader || isMain || name.startsWith("com.ilife.module.");
            if (!isAppPage) {
                return;
            }
            if (name.contains("Scan") || name.contains("Capture") || name.contains("AdActivity")) {
                return;
            }

            styleSystemBars(activity, isReader);

            if (isMain) {
                enhanceMain(activity);
            } else if (isReader) {
                enhanceReader(activity);
            } else if ("com.ilife.module.device.view.activity.DeviceCommonDetailActivity".equals(name)) {
                enhanceDeviceDetail(activity);
            } else if ("com.ilife.module.me.view.activity.setting.SettingActivity".equals(name)) {
                attachPressByName(activity, "water_mode", 0.97f);
                attachPressByName(activity, "mTvLogout", 0.97f);
            }
        } catch (Throwable ignored) {
        }
    }

    private static void styleSystemBars(Activity activity, boolean edgeToEdge) {
        try {
            Window window = activity.getWindow();
            if (window == null) {
                return;
            }
            window.setStatusBarColor(Color.TRANSPARENT);
            if (Build.VERSION.SDK_INT >= 26) {
                window.setNavigationBarColor(Color.TRANSPARENT);
            }
            if (Build.VERSION.SDK_INT >= 29) {
                window.setNavigationBarContrastEnforced(false);
            }
            View decor = window.getDecorView();
            if (decor == null) {
                return;
            }
            if (Build.VERSION.SDK_INT >= 30) {
                if (edgeToEdge) {
                    window.setDecorFitsSystemWindows(false);
                }
                WindowInsetsController ctrl = window.getInsetsController();
                if (ctrl != null) {
                    int mask = WindowInsetsController.APPEARANCE_LIGHT_STATUS_BARS
                            | WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS;
                    ctrl.setSystemBarsAppearance(mask, mask);
                }
            } else {
                int flags = decor.getSystemUiVisibility();
                flags |= View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN;
                if (edgeToEdge) {
                    flags |= View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION;
                }
                if (Build.VERSION.SDK_INT >= 23) {
                    flags |= View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR;
                }
                if (Build.VERSION.SDK_INT >= 26) {
                    flags |= View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR;
                }
                decor.setSystemUiVisibility(flags);
            }
        } catch (Throwable ignored) {
        }
    }

    private static void enhanceMain(final Activity activity) {
        final View dock = findByName(activity, "mLLBottomNav");
        final View vp = findByName(activity, "mVpHome");
        final int baseBottomMargin = dp(activity, 14);
        final int baseScrollPad = dp(activity, 108);

        if (dock != null) {
            applyGlassShadow(dock, 0x2E1A5CC8, 0x1A1A5CC8);
            attachPress(findChildByName(activity, dock, "water_nav"), 0.95f);
            attachPress(findChildByName(activity, dock, "mLlHome"), 0.95f);
            attachPress(findChildByName(activity, dock, "mLlMe"), 0.95f);

            if (dock.getTag(TAG_APPLIED) == null) {
                dock.setTag(TAG_APPLIED, Boolean.TRUE);
                dock.setOnApplyWindowInsetsListener(new View.OnApplyWindowInsetsListener() {
                    @Override
                    public WindowInsets onApplyWindowInsets(View v, WindowInsets insets) {
                        int navBottom = getBottomInset(insets);
                        cachedNavBottom = navBottom;
                        ViewGroup.LayoutParams lp = v.getLayoutParams();
                        if (lp instanceof ViewGroup.MarginLayoutParams) {
                            ViewGroup.MarginLayoutParams mlp = (ViewGroup.MarginLayoutParams) lp;
                            int target = baseBottomMargin + navBottom;
                            if (mlp.bottomMargin != target) {
                                mlp.bottomMargin = target;
                                v.setLayoutParams(mlp);
                            }
                        }
                        syncMainPages(activity, vp, baseScrollPad + navBottom);
                        return insets;
                    }
                });
                dock.requestApplyInsets();
            }
        }

        if (vp != null) {
            vp.post(new Runnable() {
                @Override
                public void run() {
                    syncMainPages(activity, vp, baseScrollPad + cachedNavBottom);
                }
            });
        }
    }

    private static void syncMainPages(Activity activity, View vp, int targetBottomPad) {
        if (vp == null) {
            return;
        }
        try {
            applyBottomPadding(findChildByName(activity, vp, "mRootView"), targetBottomPad);
            applyBottomPadding(findChildByName(activity, vp, "mLlMe"), targetBottomPad);

            View scanCard = findChildByName(activity, vp, "mLlScan");
            if (scanCard != null) {
                applyGlassShadow(scanCard, 0x380E6CE8, 0x200E6CE8);
                attachPress(scanCard, 0.975f);
            }
            attachPress(findChildByName(activity, vp, "mLlHelpCenter"), 0.975f);
            attachPress(findChildByName(activity, vp, "mLlDeviceMore"), 0.975f);
            attachPress(findChildByName(activity, vp, "mLlWallet"), 0.965f);
            attachPress(findChildByName(activity, vp, "mLlCard"), 0.965f);
        } catch (Throwable ignored) {
        }
    }

    private static void enhanceReader(final Activity activity) {
        View root = findByName(activity, "water_reader_root");
        if (root != null && root.getTag(TAG_APPLIED) == null) {
            root.setTag(TAG_APPLIED, Boolean.TRUE);
            final int extraTop = dp(activity, 12);
            final int extraBottom = dp(activity, 20);
            root.setOnApplyWindowInsetsListener(new View.OnApplyWindowInsetsListener() {
                @Override
                public WindowInsets onApplyWindowInsets(View v, WindowInsets insets) {
                    int top = getTopInset(insets);
                    int bottom = getBottomInset(insets);
                    v.setPadding(v.getPaddingLeft(), top + extraTop, v.getPaddingRight(), bottom + extraBottom);
                    return insets;
                }
            });
            root.requestApplyInsets();
        }
        attachPressByName(activity, "water_defaults", 0.97f);
        attachPressByName(activity, "water_settings", 0.97f);
        attachPressByName(activity, "water_close", 0.97f);
    }

    private static void enhanceDeviceDetail(final Activity activity) {
        View bar = findByName(activity, "mDeviceDetailUse");
        if (bar != null) {
            applyGlassShadow(bar, 0x261A5CC8, 0x141A5CC8);
            if (bar.getTag(TAG_APPLIED) == null) {
                bar.setTag(TAG_APPLIED, Boolean.TRUE);
                bar.setOnApplyWindowInsetsListener(new View.OnApplyWindowInsetsListener() {
                    @Override
                    public WindowInsets onApplyWindowInsets(View v, WindowInsets insets) {
                        int bottom = getBottomInset(insets);
                        if (v.getPaddingBottom() != bottom) {
                            v.setPadding(v.getPaddingLeft(), v.getPaddingTop(), v.getPaddingRight(), bottom);
                        }
                        return insets;
                    }
                });
                bar.requestApplyInsets();
            }
        }
        attachPressByName(activity, "mClUser", 0.97f);
        attachPressByName(activity, "mLlFollow", 0.94f);
    }

    private static void applyBottomPadding(View view, int targetBottom) {
        if (view != null && view.getPaddingBottom() != targetBottom) {
            view.setPadding(view.getPaddingLeft(), view.getPaddingTop(), view.getPaddingRight(), targetBottom);
        }
    }

    private static void applyGlassShadow(View view, int spotColor, int ambientColor) {
        if (Build.VERSION.SDK_INT >= 28 && view != null) {
            try {
                view.setOutlineSpotShadowColor(spotColor);
                view.setOutlineAmbientShadowColor(ambientColor);
            } catch (Throwable ignored) {
            }
        }
    }

    private static void attachPressByName(Activity activity, String idName, float scale) {
        View v = findByName(activity, idName);
        if (v != null) {
            attachPress(v, scale);
        }
    }

    public static void attachPress(View view, final float downScale) {
        if (view == null || view.getTag(TAG_PRESS) != null) {
            return;
        }
        view.setTag(TAG_PRESS, Boolean.TRUE);
        view.setOnTouchListener(new View.OnTouchListener() {
            @Override
            public boolean onTouch(View v, MotionEvent event) {
                int action = event.getActionMasked();
                if (action == MotionEvent.ACTION_DOWN) {
                    v.animate()
                            .scaleX(downScale)
                            .scaleY(downScale)
                            .setDuration(110L)
                            .setInterpolator(new DecelerateInterpolator())
                            .start();
                } else if (action == MotionEvent.ACTION_UP || action == MotionEvent.ACTION_CANCEL) {
                    v.animate()
                            .scaleX(1.0f)
                            .scaleY(1.0f)
                            .setDuration(220L)
                            .setInterpolator(new OvershootInterpolator(1.4f))
                            .start();
                }
                return false;
            }
        });
    }

    public static View findByName(Activity activity, String idName) {
        if (activity == null || idName == null) {
            return null;
        }
        try {
            Resources res = activity.getResources();
            int id = res.getIdentifier(idName, "id", activity.getPackageName());
            if (id != 0) {
                return activity.findViewById(id);
            }
        } catch (Throwable ignored) {
        }
        return null;
    }

    private static View findChildByName(Activity activity, View parent, String idName) {
        if (activity == null || parent == null || idName == null) {
            return null;
        }
        try {
            Resources res = activity.getResources();
            int id = res.getIdentifier(idName, "id", activity.getPackageName());
            if (id != 0) {
                return parent.findViewById(id);
            }
        } catch (Throwable ignored) {
        }
        return null;
    }

    private static int getTopInset(WindowInsets insets) {
        if (insets == null) {
            return 0;
        }
        if (Build.VERSION.SDK_INT >= 30) {
            return insets.getInsets(WindowInsets.Type.systemBars()).top;
        }
        return insets.getSystemWindowInsetTop();
    }

    private static int getBottomInset(WindowInsets insets) {
        if (insets == null) {
            return 0;
        }
        if (Build.VERSION.SDK_INT >= 30) {
            return insets.getInsets(WindowInsets.Type.systemBars()).bottom;
        }
        return insets.getSystemWindowInsetBottom();
    }

    private static int dp(Activity activity, int value) {
        return Math.round(value * activity.getResources().getDisplayMetrics().density);
    }
}
