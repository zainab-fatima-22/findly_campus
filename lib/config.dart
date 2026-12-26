import 'package:firebase_core/firebase_core.dart';

// Paste values from Firebase console > Project settings. Empty = offline demo mode.
const apiKey = '', appId = '', senderId = '', projectId = '';
const adminEmail = 'admin@cust.pk'; // keep the same in firestore.rules
const options = FirebaseOptions(
  apiKey: apiKey,
  appId: appId,
  messagingSenderId: senderId,
  projectId: projectId,
  authDomain: '$projectId.firebaseapp.com', // needed for web
);
