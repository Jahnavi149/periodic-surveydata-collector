package com.example.ema_survey_app;

import android.app.IntentService;
import android.content.Intent;
import android.util.Log;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.embedding.engine.dart.DartExecutor;

public class RescheduleService extends IntentService {
    private static final String CHANNEL = "notification_channel";

    public RescheduleService() {
        super("RescheduleService");
    }

    @Override
    protected void onHandleIntent(Intent intent) {
        Log.d("RescheduleService", "Rescheduling notifications after reboot...");

        // ✅ Initialize Flutter Engine to Call Dart Methods
        FlutterEngine flutterEngine = new FlutterEngine(getApplicationContext());
        flutterEngine.getDartExecutor().executeDartEntrypoint(
                DartExecutor.DartEntrypoint.createDefault()
        );

        // ✅ Call Flutter method to reschedule notifications
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL)
                .invokeMethod("rescheduleNotifications", null);

        Log.d("RescheduleService", "✅ Notifications rescheduled successfully.");
    }
}