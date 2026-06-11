import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:googleapis_auth/auth_io.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class FcmService {
  static const String _projectId = 'chat-89674';

  static const Map<String, dynamic> _serviceAccountJson = {
    "type": "service_account",
    "project_id": "chat-89674",
    "private_key_id": "0fe28c3d65bbf0dca278cdaa0fc152d6b503cda0",
    "private_key": "-----BEGIN PRIVATE KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQCujvqOQiAuNd4+\nW1pR9LTW4hHDg35Gw2BSy02bkOvdTqn1LHPtlNofi3Ruc9GRBeWbvYP1xvUt8iRG\nYRUvtdUeJNIUcgJatPmLtkD1If6cIdXeJtgjAgppJwfb/mOfKtp/vn4ranAj27b/\nuciL+CCOVeN/FXSwr1M4pqDTh2wgfLkgCgF2LWF/q5u9WCXX0JFTxuqpTkx3N3MU\nR91lkg5BAoSloRyXCmWnnvpaUw1r2o6mLy5URshIEyw3ALRBWQqjCFzSw5pOqkKd\nRRASpmuD8xmY+vbxTrXEl33yHpIyHE4Lo/HcfUUIrsrVo/gxRzKS+dWVGbNamrwn\n4J2iuURxAgMBAAECggEAAJh7rLuCWIuBxMbRQMvEmH1mpmb4Jjmb0TEUO23rbHZi\ngvBRHx+Ww2jZhnzJ8WRe0Pmot/xohxUQwTGjq3fOtud5i8/Msfin8pdwwkZKen6n\nSm1755uXO2OnBS89owp19xgybLQ+eYtdC2F8xGoS/nq25DcCGWmAMznF4AfvNb+Q\nRcatStqI2ubgOYuRAFSv7PyyXzd1QD9DETYu/AKf+LOZUiytjbvDqFWRSOFn1NKO\nHb8fh27LZrgz0jl4aeiBznMF5xZEYAcFDqft4tJmYY3T3qzcmIiKRzb0CEU0kcUJ\nBI5tIhxR4yn7dTn3OmGbvg1BJmGA/D1OKc1ZVdYctQKBgQDgVTvFzu7vz69Myl7n\n3DNfHVfZJ1shk0S9XDFjm5mVPhtTP7GlLwDKzOL6Hl/kOcBC9Ek2Db56efjEcQs2\nrmKKg8bJEwbiBLxOs2Cv1MSUO4y0xzDfGWjh5oryeobygeCjFMVxSCIeljrfGPXQ\ncwAadDD1MqC6GHFhguGn14QhawKBgQDHMwlBt9xtOvCVxN3L61r27WfJ8fAlgRNR\npgppR2R124ZSIsnertg6KDBzLZYLytx70l1D0HsumkIELnO6yz6m/t/31pGbIvLD\nD3SduNQiGrsLtIeEkWvhsFqH16SpRH1sgMctccGf29JJ/VDHal/gJ5YlQilev6df\nQ5iPTk88kwKBgBHJMDACtBb3VGK2OMgRQVFtNiXVZPhIgM6ynIfVMlwOzIPRLPh3\nvYxWqjhCaD/kBEZKr/NFK7DyMrMAc28mbFGnGP+gLo+E6Jkkx6mpKNzHy+QZVtqZ\nXSNr7+BBrqlTesfzQaQ1n97k8k314KdiNsPiKm+GUA/xGCwvAE0aXTN5AoGAWFGP\nfBzJ1YA5ZR34/M2n8i1GRCpJwEcfSqcknJLzvrGLN2WHPX0mD3r8KEUA7s+NvDSD\n92o7A2mPdY0m8J3mdGIy6Q6wVilDmyqCGN/25fwWDFWJdESJoXHwYaRBtG7ScUYT\niVmTcI4lCXsP0qqeQaMrle9kqkatLbapsHgW95MCgYEAgQTalDllpAl8urlur+MU\nOYitD/eclh0Gy/upwIVGS+m4VV4iKy3vdN3YGQ6eXqxyvG4YQe5c3wi9Ty3oeL/X\n0WrT+gvqCkqAssevn/xIFTOnA+50+LfY7SOnLKL9g4MQSZGGDf/RRRr6BONkeRcA\n2Uo0x0/2TwHfxWQvir1KlMM=\n-----END PRIVATE KEY-----\n",
    "client_email": "chat-89674@appspot.gserviceaccount.com",
    "client_id": "103051048457501737835",
    "auth_uri": "https://accounts.google.com/o/oauth2/auth",
    "token_uri": "https://oauth2.googleapis.com/token",
    "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
    "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/chat-89674%40appspot.gserviceaccount.com",
    "universe_domain": "googleapis.com"
  };

  static Future<String> _getAccessToken() async {
    final accountCredentials = ServiceAccountCredentials.fromJson(_serviceAccountJson);
    final scopes = ['https://www.googleapis.com/auth/firebase.messaging'];
    final authClient = await clientViaServiceAccount(accountCredentials, scopes);
    final token = authClient.credentials.accessToken.data;
    authClient.close();
    return token;
  }

  static Future<void> sendPushNotification({
    required String receiverId,
    required String title,
    required String body,
    required String senderId,
  }) async {
    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(receiverId).get();
      if (!userDoc.exists) return;

      final String? fcmToken = userDoc.data()?['fcmToken'];
      if (fcmToken == null || fcmToken.isEmpty) {
        debugPrint('FCM Token not found for user: $receiverId');
        return;
      }

      final accessToken = await _getAccessToken();

      final url = Uri.parse('https://fcm.googleapis.com/v1/projects/$_projectId/messages:send');

      final payload = {
        'message': {
          'token': fcmToken,
          'notification': {
            'title': title,
            'body': body,
          },
          'data': {
            'contactId': senderId,
            'senderId': senderId,
            'click_action': 'FLUTTER_NOTIFICATION_CLICK',
          },
        }
      };

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        debugPrint('Push notification sent successfully to $receiverId');
      } else {
        debugPrint('Failed to send push notification: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error sending push notification: $e');
    }
  }
}
