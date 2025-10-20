// src/config/firebase.ts
import * as admin from 'firebase-admin'

// Initialize Firebase Admin
const firebaseConfig = {
  projectId: process.env.FIREBASE_PROJECT_ID,
  privateKey: process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, '\n'),
  clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
}

if (
  !firebaseConfig.projectId ||
  !firebaseConfig.privateKey ||
  !firebaseConfig.clientEmail
) {
  console.warn(
    'Firebase Admin credentials not fully configured. Some features may not work.'
  )
}

try {
  admin.initializeApp({
    credential: admin.credential.cert(firebaseConfig as admin.ServiceAccount),
    projectId: firebaseConfig.projectId,
  })
} catch (error) {
  console.error('Firebase Admin initialization failed:', error)
}

export const auth = admin.auth()
export const db = admin.firestore()
export const storage = admin.storage()

export default admin
