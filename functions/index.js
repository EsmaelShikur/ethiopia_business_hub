const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

const db = admin.firestore();
const messaging = admin.messaging();

// =============================
// Send notification on new message
// =============================
exports.onNewMessage = functions.firestore
  .document("messages/{messageId}")
  .onCreate(async (snap, context) => {
    const message = snap.data();
    const { chatId, senderId, text } = message;

    // Get chat info
    const chatDoc = await db.collection("chats").doc(chatId).get();
    const chat = chatDoc.data();
    if (!chat) return null;

    // Determine recipient
    const recipientId =
      senderId === chat.userId ? null : chat.userId;
    if (!recipientId) return null;

    // Get recipient FCM token
    const userDoc = await db.collection("users").doc(recipientId).get();
    const userData = userDoc.data();
    const fcmToken = userData?.fcmToken;
    if (!fcmToken) return null;

    // Get sender name
    const senderDoc = await db.collection("users").doc(senderId).get();
    const senderName = senderDoc.data()?.name || "Someone";

    // Send push notification
    try {
      await messaging.send({
        token: fcmToken,
        notification: {
          title: senderName,
          body: message.type === "image" ? "📷 Sent a photo" : text,
        },
        data: {
          type: "message",
          chatId: chatId,
          senderId: senderId,
        },
        android: {
          priority: "high",
          notification: {
            channelId: "ethiopia_hub_channel",
            clickAction: "FLUTTER_NOTIFICATION_CLICK",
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
      });

      // Save notification to Firestore
      await db.collection("notifications").add({
        userId: recipientId,
        title: senderName,
        body: message.type === "image" ? "Sent a photo" : text,
        type: "message",
        referenceId: chatId,
        isRead: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    } catch (error) {
      console.error("Error sending notification:", error);
    }

    return null;
  });

// =============================
// Send notification on review
// =============================
exports.onNewReview = functions.firestore
  .document("reviews/{reviewId}")
  .onCreate(async (snap, context) => {
    const review = snap.data();
    const { businessId, userName, rating } = review;

    // Get business owner
    const businessDoc = await db.collection("businesses").doc(businessId).get();
    const business = businessDoc.data();
    if (!business) return null;

    const ownerId = business.ownerId;
    const ownerDoc = await db.collection("users").doc(ownerId).get();
    const fcmToken = ownerDoc.data()?.fcmToken;

    const stars = "⭐".repeat(rating);
    const notifBody = `${userName} left a ${stars} review`;

    if (fcmToken) {
      try {
        await messaging.send({
          token: fcmToken,
          notification: {
            title: `New review on ${business.name}`,
            body: notifBody,
          },
          data: {
            type: "review",
            businessId: businessId,
          },
        });
      } catch (e) {
        console.error("Error:", e);
      }
    }

    await db.collection("notifications").add({
      userId: ownerId,
      title: `New review on ${business.name}`,
      body: notifBody,
      type: "review",
      referenceId: businessId,
      isRead: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return null;
  });

// =============================
// Notify user when business is approved
// =============================
exports.onBusinessStatusChange = functions.firestore
  .document("businesses/{businessId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    // Only trigger on approval change
    if (before.isApproved === after.isApproved) return null;

    const ownerId = after.ownerId;
    const ownerDoc = await db.collection("users").doc(ownerId).get();
    const fcmToken = ownerDoc.data()?.fcmToken;

    const isApproved = after.isApproved;
    const title = isApproved
      ? `🎉 Business Approved!`
      : `Business Update`;
    const body = isApproved
      ? `${after.name} is now live on Ethiopia Business Hub!`
      : `${after.name} was not approved. Please review and resubmit.`;

    if (fcmToken) {
      try {
        await messaging.send({
          token: fcmToken,
          notification: { title, body },
          data: {
            type: isApproved ? "businessApproved" : "businessRejected",
            businessId: context.params.businessId,
          },
        });
      } catch (e) {
        console.error("Error:", e);
      }
    }

    await db.collection("notifications").add({
      userId: ownerId,
      title,
      body,
      type: isApproved ? "businessApproved" : "businessRejected",
      referenceId: context.params.businessId,
      isRead: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return null;
  });

// =============================
// Admin: Broadcast notification
// =============================
exports.sendBroadcastNotification = functions.https.onCall(
  async (data, context) => {
    // Verify admin
    if (!context.auth) {
      throw new functions.https.HttpsError("unauthenticated", "Must be logged in");
    }

    const userDoc = await db.collection("users").doc(context.auth.uid).get();
    if (userDoc.data()?.role !== "admin") {
      throw new functions.https.HttpsError("permission-denied", "Admin only");
    }

    const { title, body, targetRole } = data;

    // Get all user tokens
    let query = db.collection("users").where("isActive", "==", true);
    if (targetRole) {
      query = query.where("role", "==", targetRole);
    }

    const usersSnapshot = await query.get();
    const tokens = usersSnapshot.docs
      .map((doc) => doc.data().fcmToken)
      .filter(Boolean);

    if (tokens.length === 0) return { success: false, message: "No tokens found" };

    // Send in batches of 500
    const batchSize = 500;
    let successCount = 0;

    for (let i = 0; i < tokens.length; i += batchSize) {
      const batch = tokens.slice(i, i + batchSize);
      const result = await messaging.sendEachForMulticast({
        tokens: batch,
        notification: { title, body },
      });
      successCount += result.successCount;
    }

    return { success: true, sent: successCount };
  }
);
