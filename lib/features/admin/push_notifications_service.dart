import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PushNotificationsService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final _db = FirebaseFirestore.instance;

  // Accende le notifiche e salva il token
  Future<void> enableNotifications(String userId) async {
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true, badge: true, sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      String? token = await _fcm.getToken();
      
      if (token != null) {
        await _db.collection('users').doc(userId).update({
          'fcmToken': token,
          'pushEnabled': true, // Diciamo al server: "Puoi inviare!"
        });
      }

      _fcm.onTokenRefresh.listen((newToken) {
        _db.collection('users').doc(userId).update({'fcmToken': newToken});
      });
    }
  }

  // Spegne le notifiche eliminando il token e avvisando il server
  Future<void> disableNotifications(String userId) async {
    await _db.collection('users').doc(userId).update({
      'fcmToken': FieldValue.delete(), // Eliminiamo l'indirizzo
      'pushEnabled': false, // Diciamo al server: "Muto!"
    });
  }
}