package com.example.ema_survey_app; // ✅ Replace with your actual package name

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;
import android.app.AlarmManager;
import android.app.PendingIntent;

public class RebootReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context context, Intent intent) {
        if (Intent.ACTION_BOOT_COMPLETED.equals(intent.getAction())) {
            Log.d("RebootReceiver", "Device reboot detected. Rescheduling alarms...");

            // ✅ Restart survey notifications after reboot
            Intent serviceIntent = new Intent(context, RescheduleService.class);
            context.startService(serviceIntent);
        }
    }
}