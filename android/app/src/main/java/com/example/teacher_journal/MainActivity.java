package com.example.teacher_journal;

import android.app.Activity;
import android.content.Intent;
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
                                throw new IOException("Document is too large");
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
