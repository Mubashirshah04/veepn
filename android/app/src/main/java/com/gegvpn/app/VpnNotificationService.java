package com.gegvpn.app;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import androidx.core.app.NotificationCompat;
import io.flutter.plugin.common.MethodChannel;

public class VpnNotificationService {
    private static final String CHANNEL_ID = "vpn_notification_channel";
    private static final int NOTIFICATION_ID = 1001;
    private static final String CHANNEL_NAME = "VPN Status";
    private static final String CHANNEL_DESCRIPTION = "Shows VPN connection status and controls";
    
    private Context context;
    private NotificationManager notificationManager;
    private MethodChannel methodChannel;

    public VpnNotificationService(Context context, MethodChannel methodChannel) {
        this.context = context;
        this.methodChannel = methodChannel;
        this.notificationManager = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
        createNotificationChannel();
    }

    private void createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            NotificationChannel channel = new NotificationChannel(
                CHANNEL_ID,
                CHANNEL_NAME,
                NotificationManager.IMPORTANCE_LOW
            );
            channel.setDescription(CHANNEL_DESCRIPTION);
            channel.setShowBadge(false);
            channel.setSound(null, null);
            channel.enableLights(false);
            channel.enableVibration(false);
            notificationManager.createNotificationChannel(channel);
        }
    }

    public void showConnectedNotification(String serverName, String connectionTime) {
        showConnectedNotification(serverName, connectionTime, "0 MB");
    }

    public void showConnectedNotification(String serverName, String connectionTime, String dataUsage) {
        // Create disconnect action
        Intent disconnectIntent = new Intent(context, MainActivity.class);
        disconnectIntent.setAction("DISCONNECT_VPN");
        PendingIntent disconnectPendingIntent = PendingIntent.getActivity(
            context, 0, disconnectIntent, 
            PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE
        );

        // Create main app intent
        Intent appIntent = new Intent(context, MainActivity.class);
        PendingIntent appPendingIntent = PendingIntent.getActivity(
            context, 1, appIntent, 
            PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE
        );

        // Build notification text with connection time and data usage
        String notificationText = "Connected to " + serverName + " • " + connectionTime + " • " + dataUsage;

        Notification notification = new NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle("GEG VPN Connected")
            .setContentText(notificationText)
            .setContentIntent(appPendingIntent)
            .addAction(android.R.drawable.ic_menu_close_clear_cancel, "Disconnect", disconnectPendingIntent)
            .setOngoing(true)
            .setAutoCancel(false)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .build();

        notificationManager.notify(NOTIFICATION_ID, notification);
    }

    public void showConnectingNotification(String serverName) {
        Intent appIntent = new Intent(context, MainActivity.class);
        PendingIntent appPendingIntent = PendingIntent.getActivity(
            context, 1, appIntent, 
            PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE
        );

        Notification notification = new NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle("GEG VPN Connecting")
            .setContentText("Connecting to " + serverName + "...")
            .setContentIntent(appPendingIntent)
            .setOngoing(true)
            .setAutoCancel(false)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .build();

        notificationManager.notify(NOTIFICATION_ID, notification);
    }

    public void hideNotification() {
        notificationManager.cancel(NOTIFICATION_ID);
    }
}
