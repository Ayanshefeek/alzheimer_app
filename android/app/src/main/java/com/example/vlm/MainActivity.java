package com.example.vlm;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.provider.Telephony;
import android.telephony.SmsMessage;
import android.util.Log;

import androidx.annotation.NonNull;

import java.util.HashMap;
import java.util.Map;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {

    private static final String CHANNEL = "com.example.sms_notification_reader/channel";
    private static final String EVENTS = "com.example.sms_notification_reader/events";

    private EventChannel.EventSink eventSink;
    private BroadcastReceiver smsReceiver;

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        // Method channel
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL)
                .setMethodCallHandler((call, result) -> {
                    if (call.method.equals("startSmsListener")) {
                        startSmsReceiver();
                        result.success(null);
                    } else if (call.method.equals("stopSmsListener")) {
                        stopSmsReceiver();
                        result.success(null);
                    } else {
                        result.notImplemented();
                    }
                });

        // Event channel
        new EventChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), EVENTS)
                .setStreamHandler(new EventChannel.StreamHandler() {
                    @Override
                    public void onListen(Object arguments, EventChannel.EventSink events) {
                        eventSink = events;
                        Log.d("FlutterSMS", "EventChannel connected.");
                    }

                    @Override
                    public void onCancel(Object arguments) {
                        eventSink = null;
                        Log.d("FlutterSMS", "EventChannel disconnected.");
                    }
                });
    }

    private void startSmsReceiver() {
        if (smsReceiver != null) return;

        smsReceiver = new BroadcastReceiver() {
            @Override
            public void onReceive(Context context, Intent intent) {
                if (Telephony.Sms.Intents.SMS_RECEIVED_ACTION.equals(intent.getAction())) {
                    for (SmsMessage smsMessage : Telephony.Sms.Intents.getMessagesFromIntent(intent)) {
                        String sender = smsMessage.getOriginatingAddress();
                        String body = smsMessage.getMessageBody();

                        Log.d("SmsReceiver", "SMS received from: " + sender);
                        Log.d("SmsReceiver", "SMS body: " + body);

                        if (eventSink != null) {
                            Map<String, Object> message = new HashMap<>();
                            message.put("address", sender);
                            message.put("body", body);
                            eventSink.success(message);
                        }
                    }
                }
            }
        };

        IntentFilter filter = new IntentFilter(Telephony.Sms.Intents.SMS_RECEIVED_ACTION);
        registerReceiver(smsReceiver, filter);
        Log.d("FlutterSMS", "SMS receiver registered.");
    }

    private void stopSmsReceiver() {
        if (smsReceiver != null) {
            unregisterReceiver(smsReceiver);
            smsReceiver = null;
            Log.d("FlutterSMS", "SMS receiver unregistered.");
        }
    }
}
