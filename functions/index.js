const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

exports.onMessageCreated = functions.firestore
  .document("chats/{chatId}/messages/{messageId}")
  .onCreate(async (snapshot, context) => {
    const messageData = snapshot.data();
    if (!messageData) return null;

    const senderId = messageData.senderId;
    const receiverId = messageData.receiverId;
    const text = messageData.message || "";
    const mediaUrl = messageData.mediaUrl;

    if (!receiverId) return null;

    try {
      // 1. Fetch receiver's FCM token from Firestore
      const userDoc = await admin.firestore().collection("users").doc(receiverId).get();
      if (!userDoc.exists) {
        console.log(`FCM Trigger: User ${receiverId} not found.`);
        return null;
      }

      const userData = userDoc.data();
      const fcmToken = userData.fcmToken;

      if (!fcmToken) {
        console.log(`FCM Trigger: User ${receiverId} does not have an FCM token.`);
        return null;
      }

      // 2. Fetch sender's name to show in the notification title
      let senderName = "New Message";
      if (senderId) {
        const senderDoc = await admin.firestore().collection("users").doc(senderId).get();
        if (senderDoc.exists) {
          senderName = senderDoc.data().name || "New Message";
        }
      }

      // 3. Prepare Notification Payload
      const payload = {
        notification: {
          title: senderName,
          body: mediaUrl ? "📷 Image" : text,
        },
        data: {
          contactId: senderId || "",
          click_action: "FLUTTER_NOTIFICATION_CLICK",
        },
        token: fcmToken,
        android: {
          notification: {
            channelId: "high_importance_channel",
            priority: "high",
          },
        },
        apns: {
          payload: {
            aps: {
              sound: "default",
              badge: 1,
            },
          },
        },
      };

      // 4. Send notification
      const response = await admin.messaging().send(payload);
      console.log("FCM Trigger: Successfully sent push notification:", response);
      return response;
    } catch (error) {
      console.error("FCM Trigger ERROR: Error sending push notification:", error);
      return null;
    }
  });
