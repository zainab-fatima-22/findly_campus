import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'config.dart';

const categories = ['ID card', 'Wallet', 'Keys', 'Books', 'Bottle', 'Other'];

enum Status { available, claimed, returned }

class Item {
  Item(this.name, this.category, this.place, this.details, this.date,
      {required this.lost, this.id = '', this.owner = '', this.claimedBy = '', this.rejected = '', this.status = Status.available, this.photo});
  final String id, name, category, place, details, owner;
  final DateTime date;
  final bool lost;
  final Uint8List? photo;
  String claimedBy, rejected;
  Status status;
  String get day => '${date.day}/${date.month}/${date.year}';
}

class Store extends ChangeNotifier {
  bool cloud = false;
  String email = '', userName = '';
  List<Item> items = [
    Item('Student ID card', 'ID card', 'Library, first floor', 'Card in a clear holder.', DateTime(2026, 12, 22), lost: false, id: '1'),
    Item('Brown leather wallet', 'Wallet', 'Cafeteria', 'Has a small stitched logo.', DateTime(2026, 12, 21), lost: true, id: '2'),
    Item('Keys with green fob', 'Keys', 'Parking area', 'Two keys on one ring.', DateTime(2026, 12, 20), lost: false, id: '3'),
  ];
  final _users = <String, (String, String)>{'demo@cust.pk': ('Demo Student', '123456'), adminEmail: ('Admin', '123456')};
  final _claims = <String, String>{};
  StreamSubscription? _feed;
  bool loading = false;
  String? feedError;

  bool get admin => email == adminEmail;
  bool mine(Item i) => i.owner == email;
  CollectionReference<Map<String, dynamic>> get _items => FirebaseFirestore.instance.collection('items');
  DocumentReference<Map<String, dynamic>> _claim(Item i) => FirebaseFirestore.instance.collection('claims').doc(i.id);

  /// Returns an error message, or null on success.
  Future<String?> signIn(String mail, String pass, {String? name}) async {
    if (!cloud) {
      if (name != null) {
        if (_users.containsKey(mail)) return 'This email already has an account. Log in.';
        _users[mail] = (name, pass);
      } else if (_users[mail]?.$2 != pass) {
        return 'Email or password is incorrect';
      }
      email = mail;
      userName = _users[mail]!.$1;
      return null;
    }
    try {
      final auth = FirebaseAuth.instance;
      if (name != null) {
        final result = await auth.createUserWithEmailAndPassword(email: mail, password: pass);
        await result.user!.updateDisplayName(name);
        await result.user!.reload();
      } else {
        await auth.signInWithEmailAndPassword(email: mail, password: pass);
      }
      resume();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Could not sign in';
    }
  }

  Future<String?> rename(String name) async {
    try {
      if (cloud) {
        await FirebaseAuth.instance.currentUser!.updateDisplayName(name);
      } else {
        _users[email] = (name, _users[email]!.$2);
      }
      userName = name;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Could not save the name';
    }
  }

  Future<String?> changePassword(String old, String fresh) async {
    if (!cloud) {
      if (_users[email]!.$2 != old) return 'Current password is incorrect';
      _users[email] = (userName, fresh);
      return null;
    }
    try {
      final user = FirebaseAuth.instance.currentUser!;
      await user.reauthenticateWithCredential(EmailAuthProvider.credential(email: email, password: old));
      await user.updatePassword(fresh);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Could not change the password';
    }
  }

  Future<String> resetPassword(String mail) async {
    if (!cloud) return 'Password reset needs Firebase to be connected';
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: mail);
      return 'If that account exists, a reset link has been sent';
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Could not send the reset link';
    }
  }

  void resume() {
    final user = FirebaseAuth.instance.currentUser!;
    email = user.email!;
    userName = user.displayName ?? email.split('@').first;
    _feed?.cancel();
    items = [];
    loading = true;
    feedError = null;
    _feed = _items.orderBy('date', descending: true).snapshots().listen((snap) {
      items = [
        for (final d in snap.docs)
          Item(d['name'], d['category'], d['place'], d['details'], (d['date'] as Timestamp).toDate(),
              id: d.id, lost: d['lost'], owner: d['owner'], claimedBy: d['claimedBy'], rejected: d.data()['rejected'] ?? '',
              status: Status.values.byName(d['status']), photo: (d['photo'] as Blob?)?.bytes)
      ];
      loading = false;
      feedError = null;
      notifyListeners();
    }, onError: (Object e) {
      debugPrint('Feed error: $e');
      loading = false;
      feedError = 'Could not load reports. Check your internet and Firestore rules, then log in again.';
      notifyListeners();
    });
  }

  Future<void> signOut() async {
    await _feed?.cancel();
    if (cloud) await FirebaseAuth.instance.signOut();
    email = userName = '';
  }

  Future<void> add(Item i) async {
    if (cloud) {
      await _items.add({
        'name': i.name, 'category': i.category, 'place': i.place, 'details': i.details,
        'date': Timestamp.fromDate(i.date), 'lost': i.lost, 'owner': email, 'claimedBy': '',
        'status': 'available', 'photo': i.photo == null ? null : Blob(i.photo!),
      });
    } else {
      items.insert(0, Item(i.name, i.category, i.place, i.details, i.date, lost: i.lost, id: '${DateTime.now().microsecondsSinceEpoch}', owner: email, photo: i.photo));
      notifyListeners();
    }
  }

  Future<void> edit(Item old, Item i) async {
    if (cloud) {
      await _items.doc(old.id).update({
        'name': i.name, 'category': i.category, 'place': i.place, 'details': i.details,
        'date': Timestamp.fromDate(i.date), 'lost': i.lost, 'photo': i.photo == null ? null : Blob(i.photo!),
      });
    } else {
      final at = items.indexWhere((x) => x.id == old.id);
      if (at < 0) return;
      items[at] = Item(i.name, i.category, i.place, i.details, i.date, lost: i.lost, id: old.id, owner: old.owner, rejected: old.rejected, photo: i.photo);
      notifyListeners();
    }
  }

  Future<void> _update(Item i, Status status, String claimedBy) async {
    if (cloud) {
      await _items.doc(i.id).update({'status': status.name, 'claimedBy': claimedBy});
    } else {
      i.status = status;
      i.claimedBy = claimedBy;
      notifyListeners();
    }
  }

  Future<void> claim(Item i, String proof) async {
    if (cloud) {
      final batch = FirebaseFirestore.instance.batch();
      batch.set(_claim(i), {'proof': proof, 'claimer': email, 'owner': i.owner});
      batch.update(_items.doc(i.id), {'status': 'claimed', 'claimedBy': email});
      await batch.commit();
    } else {
      _claims[i.id] = proof;
      await _update(i, Status.claimed, email);
    }
  }

  Future<String> proof(Item i) async => cloud ? '${(await _claim(i).get()).data()?['proof'] ?? ''}' : _claims[i.id] ?? '';

  Future<void> approve(Item i) => _update(i, Status.returned, i.claimedBy);

  Future<void> reject(Item i) async {
    final claimer = i.claimedBy;
    if (cloud) {
      await _items.doc(i.id).update({'status': 'available', 'claimedBy': '', 'rejected': claimer});
      await _claim(i).delete();
    } else {
      i.rejected = claimer;
      await _update(i, Status.available, '');
    }
  }

  Future<void> remove(Item i) async {
    if (cloud) {
      if (i.claimedBy.isNotEmpty) await _claim(i).delete();
      await _items.doc(i.id).delete();
    } else {
      items.remove(i);
      notifyListeners();
    }
  }
}

final store = Store();
