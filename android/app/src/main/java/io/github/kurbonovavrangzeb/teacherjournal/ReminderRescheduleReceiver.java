package io.github.kurbonovavrangzeb.teacherjournal;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import androidx.work.Data;
import androidx.work.ExistingWorkPolicy;
import androidx.work.OneTimeWorkRequest;
import androidx.work.WorkManager;
import dev.fluttercommunity.workmanager.BackgroundWorker;

public class ReminderRescheduleReceiver extends BroadcastReceiver {
    private static final String REFRESH_TASK = "teacher-journal.reminders.refresh";

    @Override
    public void onReceive(Context context, Intent intent) {
        Data data = new Data.Builder()
                .putString(BackgroundWorker.DART_TASK_KEY, REFRESH_TASK)
                .build();
        OneTimeWorkRequest request = new OneTimeWorkRequest.Builder(BackgroundWorker.class)
                .setInputData(data)
                .build();
        PendingResult pending = goAsync();
        try {
            WorkManager.getInstance(context)
                    .enqueueUniqueWork(REFRESH_TASK, ExistingWorkPolicy.APPEND_OR_REPLACE, request)
                    .getResult().addListener(pending::finish, Runnable::run);
        } catch (RuntimeException error) {
            pending.finish();
        }
    }
}
