package io.github.kurbonovavrangzeb.teacherjournal;

import android.app.Activity;
import android.content.Intent;
import android.content.ComponentName;
import android.content.pm.PackageManager;
import android.os.Build;
import android.provider.Settings;
import java.util.ArrayList;
import java.util.List;
import android.net.Uri;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private static final int OPEN_DOCUMENT = 5412;
    private static final int SAVE_DOCUMENT = 5413;
    private static final int DOCUMENT_LIMIT = 64 * 1024 * 1024;
    private MethodChannel.Result pending;
    private byte[] output;

    @Override
    public void configureFlutterEngine(FlutterEngine engine) {
        super.configureFlutterEngine(engine);
        new MethodChannel(engine.getDartExecutor().getBinaryMessenger(),
                "teacher_journal/contacts").setMethodCallHandler((call, result) -> {
            String number = call.arguments instanceof String ? (String) call.arguments : "";
            if (!number.matches("\\+?[0-9]{5,15}")) {
                result.success(false);
                return;
            }
            Intent intent;
            switch (call.method) {
                case "call":
                    intent = new Intent(Intent.ACTION_DIAL, Uri.fromParts("tel", number, null));
                    break;
                case "sms":
                    intent = new Intent(Intent.ACTION_SENDTO, Uri.fromParts("smsto", number, null));
                    break;
                case "telegram":
                    intent = new Intent(Intent.ACTION_VIEW, Uri.parse("tg://resolve").buildUpon()
                            .appendQueryParameter("phone", number.replace("+", "")).build());
                    break;
                case "whatsapp":
                    intent = new Intent(Intent.ACTION_VIEW, Uri.parse("whatsapp://send").buildUpon()
                            .appendQueryParameter("phone", number.replace("+", "")).build());
                    break;
                default:
                    result.notImplemented();
                    return;
            }
            try {
                startActivity(intent);
                result.success(true);
            } catch (android.content.ActivityNotFoundException | SecurityException error) {
                result.success(false);
            }
        });
        new MethodChannel(engine.getDartExecutor().getBinaryMessenger(),
                "teacher_journal/settings").setMethodCallHandler((call, result) -> {
            if (!call.method.equals("notifications")) {
                result.notImplemented();
                return;
            }
            try {
                Intent intent = Build.VERSION.SDK_INT >= 26
                        ? new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                            .putExtra(Settings.EXTRA_APP_PACKAGE, getPackageName())
                        : new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                            Uri.fromParts("package", getPackageName(), null));
                startActivity(intent);
                result.success(null);
            } catch (RuntimeException error) {
                result.error("settings", error.getMessage(), null);
            }
        });
        new MethodChannel(engine.getDartExecutor().getBinaryMessenger(),
                "teacher_journal/launcher").setMethodCallHandler((call, result) -> {
            if (!call.method.equals("apply")) {
                result.notImplemented();
                return;
            }
            try {
                applyLauncherIcon((String) call.arguments);
                result.success(null);
            } catch (RuntimeException error) {
                result.error("launcher", error.getMessage(), null);
            }
        });
        new MethodChannel(engine.getDartExecutor().getBinaryMessenger(),
                "teacher_journal/documents").setMethodCallHandler((call, result) -> {
            boolean save = call.method.equals("save");
            if (!save && !call.method.equals("open")) {
                result.notImplemented();
                return;
            }
            if (pending != null) {
                result.error("busy", "A document is already open", null);
                return;
            }
            Intent intent = new Intent(save ? Intent.ACTION_CREATE_DOCUMENT : Intent.ACTION_OPEN_DOCUMENT);
            intent.addCategory(Intent.CATEGORY_OPENABLE);
            intent.setType(call.argument("type"));
            if (save) {
                intent.putExtra(Intent.EXTRA_TITLE, (String) call.argument("name"));
                output = call.argument("bytes");
            }
            pending = result;
            try {
                startActivityForResult(intent, save ? SAVE_DOCUMENT : OPEN_DOCUMENT);
            } catch (RuntimeException error) {
                pending = null;
                output = null;
                result.error("document", error.getMessage(), null);
            }
        });
    }

    private void applyLauncherIcon(String selected) {
        String[] names = {"journal", "book", "calendar", "cap", "initials", "minimal"};
        PackageManager manager = getPackageManager();
        List<ComponentName> changes = new ArrayList<>();
        ComponentName preferred = null;
        for (int i = 0; i < names.length; i++) {
            String name = names[i];
            String alias = "Launcher" + Character.toUpperCase(name.charAt(0)) + name.substring(1);
            ComponentName component = new ComponentName(getPackageName(),
                    getPackageName() + "." + alias);
            boolean desired = name.equals(selected);
            if (desired) preferred = component;
            int state = manager.getComponentEnabledSetting(component);
            boolean enabled = state == PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                    || (i == 0 && state == PackageManager.COMPONENT_ENABLED_STATE_DEFAULT);
            if (enabled != desired) changes.add(component);
        }
        if (preferred == null) throw new IllegalArgumentException("Unknown launcher icon");
        if (changes.isEmpty()) return;
        int keepRunning = PackageManager.DONT_KILL_APP;
        if (Build.VERSION.SDK_INT >= 33) {
            List<PackageManager.ComponentEnabledSetting> batch = new ArrayList<>();
            for (ComponentName component : changes) {
                int state = component.equals(preferred) ? PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                        : PackageManager.COMPONENT_ENABLED_STATE_DISABLED;
                batch.add(new PackageManager.ComponentEnabledSetting(component, state, keepRunning));
            }
            manager.setComponentEnabledSettings(batch);
        } else {
            if (changes.contains(preferred)) manager.setComponentEnabledSetting(preferred,
                    PackageManager.COMPONENT_ENABLED_STATE_ENABLED, keepRunning);
            for (ComponentName component : changes) {
                if (!component.equals(preferred)) manager.setComponentEnabledSetting(component,
                        PackageManager.COMPONENT_ENABLED_STATE_DISABLED, keepRunning);
            }
        }
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode != OPEN_DOCUMENT && requestCode != SAVE_DOCUMENT) return;
        MethodChannel.Result callback = pending;
        byte[] bytes = output;
        pending = null;
        output = null;
        if (callback == null) return;
        boolean save = requestCode == SAVE_DOCUMENT;
        Uri uri = data == null ? null : data.getData();
        if (resultCode != Activity.RESULT_OK || uri == null) {
            callback.success(save ? false : null);
            return;
        }
        new Thread(() -> {
            try {
                Object value;
                if (save) {
                    try (OutputStream stream = getContentResolver().openOutputStream(uri, "wt")) {
                        if (stream == null || bytes == null) throw new IOException("Document unavailable");
                        stream.write(bytes);
                    }
                    value = true;
                } else {
                    try (InputStream stream = getContentResolver().openInputStream(uri)) {
                        if (stream == null) throw new IOException("Document unavailable");
                        ByteArrayOutputStream contents = new ByteArrayOutputStream();
                        byte[] buffer = new byte[16384];
                        for (int length; (length = stream.read(buffer)) != -1; ) {
                            if (contents.size() > DOCUMENT_LIMIT - length) {
                                int minimumSize = contents.size() + length;
                                runOnUiThread(() -> callback.error(
                                        "document_too_large", "Document is too large", minimumSize));
                                return;
                            }
                            contents.write(buffer, 0, length);
                        }
                        value = contents.toByteArray();
                    }
                }
                runOnUiThread(() -> callback.success(value));
            } catch (IOException | RuntimeException error) {
                runOnUiThread(() -> callback.error("document", error.getMessage(), null));
            }
        }, "journal-document").start();
    }
}
