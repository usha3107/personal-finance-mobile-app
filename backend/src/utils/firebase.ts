import * as admin from 'firebase-admin';

let firebaseInitialized = false;

try {
  if (process.env.FIREBASE_PROJECT_ID && process.env.FIREBASE_PROJECT_ID !== 'your-firebase-project-id') {
    admin.initializeApp({
      projectId: process.env.FIREBASE_PROJECT_ID,
    });
    firebaseInitialized = true;
    console.log('Firebase Admin SDK initialized successfully');
  } else {
    console.warn('Firebase Admin SDK not initialized: FIREBASE_PROJECT_ID not configured');
  }
} catch (error) {
  console.warn('Firebase Admin SDK initialization failed:', error);
}

export async function sendPushNotification(
  pushToken: string,
  title: string,
  body: string,
  data?: Record<string, string>
): Promise<boolean> {
  if (!firebaseInitialized) {
    console.warn('Firebase not initialized, skipping push notification');
    return false;
  }

  try {
    await admin.messaging().send({
      token: pushToken,
      notification: {
        title,
        body,
      },
      data: data || {},
    });
    return true;
  } catch (error) {
    console.error('Failed to send push notification:', error);
    return false;
  }
}

export { firebaseInitialized };
