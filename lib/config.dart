import 'package:firebase_core/firebase_core.dart';

// Firebase configuration for Findly Campus (project: findly-campus-8ccd0).
const apiKey = 'AIzaSyA7hgVPIwvAcXTatpclh1hn5zNV-UnlnfM';
const appId = '1:303801464644:web:08c1332bb409a33ccb4911';
const senderId = '303801464644';
const projectId = 'findly-campus-8ccd0';
const adminEmail = 'admin@cust.pk'; // keep the same in firestore.rules
const options = FirebaseOptions(
  apiKey: apiKey,
  appId: appId,
  messagingSenderId: senderId,
  projectId: projectId,
  authDomain: '$projectId.firebaseapp.com',
  storageBucket: '$projectId.firebasestorage.app',
);
