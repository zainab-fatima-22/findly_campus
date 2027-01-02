import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'config.dart';

const categories = ['ID card', 'Wallet', 'Keys', 'Phone', 'Electronics', 'Bag', 'Books', 'Bottle', 'Clothing', 'Other'];
const locations = ['Library', 'Cafeteria', 'Block A', 'Block B', 'Block C', 'Labs', 'Auditorium', 'Mosque', 'Sports ground', 'Parking', 'Hostel', 'Other'];

enum Status { available, claimed, returned }

class Message {
  Message(this.from, this.text, this.at);
  final String from, text;
  final DateTime at;
}

class Item {
  Item(this.name, this.category, this.place, this.details, this.date,
      {required this.lost,
      this.id = '',
      this.owner = '',
      this.ownerName = '',
      this.location = 'Other',
      this.reward = 0,
      this.urgent = false,
      this.question = '',
      this.claimedBy = '',
      this.rejected = '',
      this.status = Status.available,
      this.photo,
      DateTime? created,
      this.claimedAt,
      this.returnedAt,
      List<String>? flags})
      : created = created ?? DateTime.now(),
        flags = flags ?? [];
  final String id, name, category, place, details, owner, ownerName, location, question;
  final DateTime date, created;
  final bool lost, urgent;
  final int reward;
  final Uint8List? photo;
  String claimedBy, rejected;
  Status status;
  DateTime? claimedAt, returnedAt;
  List<String> flags;
  String get day => '${date.day}/${date.month}/${date.year}';
  bool get old => DateTime.now().difference(date).inDays > 30;

  /// The person who handed the item back (gets karma).
  String get helper => status != Status.returned ? '' : (lost ? claimedBy : owner);
  String get who => ownerName.isNotEmpty ? ownerName : owner.split('@').first;

  Map<String, dynamic> toMap() => {
        'name': name, 'category': category, 'place': place, 'details': details, 'date': Timestamp.fromDate(date),
        'lost': lost, 'location': location, 'reward': reward, 'urgent': urgent, 'question': question,
        'photo': photo == null ? null : Blob(photo!),
      };
}

String ago(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes}m ago';
  if (d.inHours < 24) return '${d.inHours}h ago';
  if (d.inDays < 7) return '${d.inDays}d ago';
  return '${t.day}/${t.month}/${t.year}';
}

/// 0-100 likelihood that [a] and [b] are the same object (one lost, one found).
int matchScore(Item a, Item b) {
  if (a.lost == b.lost || a.id == b.id) return 0;
  var s = 0.0;
  if (a.category == b.category) s += 40;
  if (a.location == b.location && a.location != 'Other') s += 20;
  Set<String> words(Item i) => '${i.name} ${i.details} ${i.place}'.toLowerCase().split(RegExp(r'[^a-z0-9]+')).where((w) => w.length > 2).toSet();
  final wa = words(a), wb = words(b);
  if (wa.isNotEmpty && wb.isNotEmpty) s += 30 * wa.intersection(wb).length / (wa.length < wb.length ? wa.length : wb.length);
  final days = a.date.difference(b.date).inDays.abs();
  if (days <= 7) s += 10 * (1 - days / 7);
  return s.round().clamp(0, 100);
}

class Award {
  const Award(this.name, this.emoji, this.hint);
  final String name, emoji, hint;
}

class Store extends ChangeNotifier {
  bool cloud = false, dark = false, customIcons = true, claimAlerts = true, matchAlerts = true;
  String email = '', userName = '';
  List<Item> items = _seed();
  final _users = <String, (String, String)>{
    'demo@cust.pk': ('Demo Student', '123456'),
    adminEmail: ('Admin', '123456'),
    'ali@cust.pk': ('Ali Raza', '123456'),
    'hira@cust.pk': ('Hira Khan', '123456'),
  };
  final _claims = <String, String>{
    '3': 'There are 2 silver keys on the ring with a green rubber fob.',
  };
  final chats = <String, List<Message>>{
    '3': [
      Message('ali@cust.pk', 'Hi! I think those are my bike keys — 2 keys on one ring with the green fob.', DateTime.now().subtract(const Duration(hours: 2))),
      Message('demo@cust.pk', 'Hey Ali, sounds right! Want to meet at the Library desk at 3 PM?', DateTime.now().subtract(const Duration(hours: 1, minutes: 35))),
    ],
  };
  final bookmarks = <String>{};
  final seen = <String>{};
  StreamSubscription? _feed, _userSub;
  final _chatSubs = <String, StreamSubscription>{};
  bool loading = false;
  String? feedError;

  static List<Item> _seed() {
    final n = DateTime.now();
    DateTime d(int days, [int h = 0]) => n.subtract(Duration(days: days, hours: h));
    return [
      Item('Student ID card', 'ID card', 'First floor, near the printers', 'Card in a clear holder with a blue lanyard.', d(0, 3), lost: false, id: '1', owner: 'ali@cust.pk', ownerName: 'Ali Raza', location: 'Library', question: 'What colour is the lanyard?', created: d(0, 3)),
      Item('Brown leather wallet', 'Wallet', 'Near the tea counter', 'Has a small stitched logo and a metro card inside.', d(1), lost: true, id: '2', owner: 'hira@cust.pk', ownerName: 'Hira Khan', location: 'Cafeteria', reward: 500, urgent: true, created: d(1)),
      Item('Keys with green fob', 'Keys', 'Bike stand row 2', 'Two keys on one ring, green rubber fob.', d(2), lost: false, id: '3', owner: 'demo@cust.pk', ownerName: 'Demo Student', location: 'Parking', question: 'How many keys are on the ring?', status: Status.claimed, claimedBy: 'ali@cust.pk', claimedAt: d(0, 2), created: d(2)),
      Item('Black AirPods case', 'Electronics', 'Lab 3, back row', 'Matte black case, small scratch on the lid.', d(0, 6), lost: true, id: '4', owner: 'ali@cust.pk', ownerName: 'Ali Raza', location: 'Labs', reward: 1000, created: d(0, 6)),
      Item('Wireless earbuds case', 'Electronics', 'Computer lab', 'Found a black earbuds case on a desk.', d(0, 2), lost: false, id: '5', owner: 'hira@cust.pk', ownerName: 'Hira Khan', location: 'Labs', question: 'Any marks on the case?', created: d(0, 2)),
      Item('Calculus textbook', 'Books', 'Room B-12', 'Thomas Calculus, name written on first page.', d(3), lost: true, id: '6', owner: 'demo@cust.pk', ownerName: 'Demo Student', location: 'Block B', created: d(3)),
      Item('Steel water bottle', 'Bottle', 'Wudu area', 'Green Milton bottle with stickers.', d(4), lost: false, id: '7', owner: 'ali@cust.pk', ownerName: 'Ali Raza', location: 'Mosque', status: Status.returned, claimedBy: 'hira@cust.pk', created: d(4), returnedAt: d(3)),
      Item('Grey hoodie', 'Clothing', 'Bleachers', 'Plain grey hoodie, size M.', d(5), lost: false, id: '8', owner: 'hira@cust.pk', ownerName: 'Hira Khan', location: 'Sports ground', status: Status.returned, claimedBy: 'ali@cust.pk', created: d(5), returnedAt: d(4)),
      Item('Samsung phone', 'Phone', 'Main hall seats', 'Blue cover, cracked corner.', d(1, 4), lost: true, id: '9', owner: 'hira@cust.pk', ownerName: 'Hira Khan', location: 'Auditorium', urgent: true, reward: 2000, created: d(1, 4)),
      Item('Laptop bag', 'Bag', 'Corridor bench', 'Black Dell laptop bag, empty.', d(6), lost: false, id: '10', owner: 'demo@cust.pk', ownerName: 'Demo Student', location: 'Block A', status: Status.returned, claimedBy: 'ali@cust.pk', created: d(6), returnedAt: d(5)),
    ];
  }

  bool get admin => email == adminEmail;
  bool mine(Item i) => i.owner == email;
  String nameOf(String mail) {
    if (mail.isEmpty) return '';
    if (mail == email && userName.isNotEmpty) return userName;
    final u = _users[mail];
    if (u != null) return u.$1;
    for (final i in items) {
      if (i.owner == mail && i.ownerName.isNotEmpty) return i.ownerName;
    }
    return mail.split('@').first;
  }
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _items => _db.collection('items');
  DocumentReference<Map<String, dynamic>> _claim(Item i) => _db.collection('claims').doc(i.id);

  void toggleDark() {
    dark = !dark;
    notifyListeners();
  }

  void toggleCustomIcons(bool v) {
    customIcons = v;
    notifyListeners();
    if (cloud && email.isNotEmpty) {
      _db.collection('users').doc(email).set({'customIcons': v}, SetOptions(merge: true));
    }
  }

  void toggleClaimAlerts(bool v) {
    claimAlerts = v;
    notifyListeners();
    if (cloud && email.isNotEmpty) {
      _db.collection('users').doc(email).set({'claimAlerts': v}, SetOptions(merge: true));
    }
  }

  void toggleMatchAlerts(bool v) {
    matchAlerts = v;
    notifyListeners();
    if (cloud && email.isNotEmpty) {
      _db.collection('users').doc(email).set({'matchAlerts': v}, SetOptions(merge: true));
    }
  }

  void markSeen(String key) {
    if (seen.add(key)) notifyListeners();
  }

  void markAllSeen(Iterable<String> keys) {
    final before = seen.length;
    seen.addAll(keys);
    if (seen.length != before) notifyListeners();
  }

  // ---------- gamification ----------
  int karmaOf(String mail) =>
      items.where((i) => i.owner == mail).length * 2 + items.where((i) => i.helper == mail).length * 10;
  int returnedBy(String mail) => items.where((i) => i.helper == mail).length;

  List<Award> badgesOf(String mail) {
    final posts = items.where((i) => i.owner == mail).length, helped = returnedBy(mail);
    return [
      if (posts >= 1) const Award('First post', '📝', 'Posted your first report'),
      if (helped >= 1) const Award('Good Samaritan', '🤝', 'Returned an item'),
      if (helped >= 3) const Award('Campus Hero', '🦸', 'Returned 3 items'),
      if (posts >= 5) const Award('Active', '🔥', 'Posted 5 reports'),
      if (karmaOf(mail) >= 50) const Award('Legend', '🏆', '50 karma points'),
    ];
  }

  List<(String, String, int)> leaderboard() {
    final names = <String, String>{};
    for (final i in items) {
      names[i.owner] = i.who;
      if (i.claimedBy.isNotEmpty) names.putIfAbsent(i.claimedBy, () => i.claimedBy.split('@').first);
    }
    if (email.isNotEmpty) names[email] = userName;
    final list = [for (final e in names.entries) (e.key, e.value, karmaOf(e.key))]..sort((a, b) => b.$3.compareTo(a.$3));
    return list;
  }

  List<(Item, int)> matchesFor(Item i) {
    final list = [for (final o in items) if (o.status == Status.available) (o, matchScore(i, o))]
        .where((m) => m.$2 >= 40)
        .toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));
    return list;
  }

  // ---------- auth ----------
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
      notifyListeners();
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

  static DateTime? _t(dynamic v) => v is Timestamp ? v.toDate() : null;

  void resume() {
    final user = FirebaseAuth.instance.currentUser!;
    email = user.email!;
    userName = user.displayName ?? email.split('@').first;
    _feed?.cancel();
    _userSub?.cancel();
    items = [];
    chats.clear();
    loading = true;
    feedError = null;
    _feed = _items.orderBy('date', descending: true).snapshots().listen((snap) {
      items = [
        for (final d in snap.docs)
          () {
            final m = d.data();
            return Item(m['name'], m['category'], m['place'], m['details'], (m['date'] as Timestamp).toDate(),
                id: d.id,
                lost: m['lost'],
                owner: m['owner'],
                ownerName: m['ownerName'] ?? '',
                location: m['location'] ?? 'Other',
                reward: (m['reward'] ?? 0) as int,
                urgent: m['urgent'] ?? false,
                question: m['question'] ?? '',
                claimedBy: m['claimedBy'] ?? '',
                rejected: m['rejected'] ?? '',
                status: Status.values.byName(m['status']),
                photo: (m['photo'] as Blob?)?.bytes,
                created: _t(m['created']),
                claimedAt: _t(m['claimedAt']),
                returnedAt: _t(m['returnedAt']),
                flags: List<String>.from(m['flags'] ?? const []));
          }()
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
    _userSub = _db.collection('users').doc(email).snapshots().listen((s) {
      final d = s.data();
      bookmarks
        ..clear()
        ..addAll(List<String>.from(d?['bookmarks'] ?? const []));
      if (d?['claimAlerts'] is bool) claimAlerts = d!['claimAlerts'] as bool;
      if (d?['matchAlerts'] is bool) matchAlerts = d!['matchAlerts'] as bool;
      if (d?['customIcons'] is bool) customIcons = d!['customIcons'] as bool;
      notifyListeners();
    }, onError: (_) {});
  }

  Future<void> signOut() async {
    await _feed?.cancel();
    await _userSub?.cancel();
    for (final s in _chatSubs.values) {
      await s.cancel();
    }
    _chatSubs.clear();
    if (cloud) await FirebaseAuth.instance.signOut();
    email = userName = '';
    bookmarks.clear();
    seen.clear();
    if (cloud) {
      items = [];
      chats.clear();
    }
  }

  // ---------- items ----------
  Future<void> add(Item i) async {
    if (cloud) {
      await _items.add({
        ...i.toMap(),
        'owner': email, 'ownerName': userName, 'claimedBy': '', 'status': 'available',
        'created': FieldValue.serverTimestamp(), 'flags': <String>[],
      });
    } else {
      items.insert(
          0,
          Item(i.name, i.category, i.place, i.details, i.date,
              lost: i.lost, id: '${DateTime.now().microsecondsSinceEpoch}', owner: email, ownerName: userName,
              location: i.location, reward: i.reward, urgent: i.urgent, question: i.question, photo: i.photo));
      notifyListeners();
    }
  }

  Future<void> edit(Item old, Item i) async {
    if (cloud) {
      await _items.doc(old.id).update(i.toMap());
    } else {
      final at = items.indexWhere((x) => x.id == old.id);
      if (at < 0) return;
      items[at] = Item(i.name, i.category, i.place, i.details, i.date,
          lost: i.lost, id: old.id, owner: old.owner, ownerName: old.ownerName, rejected: old.rejected,
          location: i.location, reward: i.reward, urgent: i.urgent, question: i.question, photo: i.photo,
          created: old.created, flags: old.flags);
      notifyListeners();
    }
  }

  Future<void> claim(Item i, String proof) async {
    if (cloud) {
      final batch = _db.batch();
      batch.set(_claim(i), {'proof': proof, 'claimer': email, 'owner': i.owner});
      batch.update(_items.doc(i.id), {'status': 'claimed', 'claimedBy': email, 'claimedAt': FieldValue.serverTimestamp()});
      await batch.commit();
    } else {
      _claims[i.id] = proof;
      i
        ..status = Status.claimed
        ..claimedBy = email
        ..claimedAt = DateTime.now();
      notifyListeners();
    }
  }

  Future<String> proof(Item i) async => cloud ? '${(await _claim(i).get()).data()?['proof'] ?? ''}' : _claims[i.id] ?? '';

  Future<void> approve(Item i) async {
    if (cloud) {
      await _items.doc(i.id).update({'status': 'returned', 'returnedAt': FieldValue.serverTimestamp()});
    } else {
      i
        ..status = Status.returned
        ..returnedAt = DateTime.now();
      notifyListeners();
    }
  }

  Future<void> reject(Item i) async {
    final claimer = i.claimedBy;
    if (cloud) {
      await _items.doc(i.id).update({'status': 'available', 'claimedBy': '', 'rejected': claimer, 'claimedAt': null});
      await _claim(i).delete();
    } else {
      i
        ..rejected = claimer
        ..status = Status.available
        ..claimedBy = ''
        ..claimedAt = null;
      notifyListeners();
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

  Future<void> flag(Item i) async {
    if (i.flags.contains(email)) return;
    if (cloud) {
      await _items.doc(i.id).update({'flags': FieldValue.arrayUnion([email])});
    } else {
      i.flags.add(email);
      notifyListeners();
    }
  }

  Future<void> clearFlags(Item i) async {
    if (cloud) {
      await _items.doc(i.id).update({'flags': <String>[]});
    } else {
      i.flags.clear();
      notifyListeners();
    }
  }

  // ---------- bookmarks ----------
  Future<void> toggleBookmark(Item i) async {
    final had = bookmarks.contains(i.id);
    had ? bookmarks.remove(i.id) : bookmarks.add(i.id);
    notifyListeners();
    if (cloud) {
      await _db.collection('users').doc(email).set({
        'bookmarks': had ? FieldValue.arrayRemove([i.id]) : FieldValue.arrayUnion([i.id]),
      }, SetOptions(merge: true));
    }
  }

  // ---------- chat ----------
  bool canChat(Item i) => i.claimedBy.isNotEmpty && (mine(i) || i.claimedBy == email || admin);

  void watchChat(Item i) {
    if (!cloud || _chatSubs.containsKey(i.id)) return;
    _chatSubs[i.id] = _db.collection('chats').doc(i.id).collection('messages').orderBy('at').snapshots().listen((s) {
      chats[i.id] = [for (final d in s.docs) Message(d['from'], d['text'], _t(d.data()['at']) ?? DateTime.now())];
      notifyListeners();
    }, onError: (_) {});
  }

  Future<void> send(Item i, String text) async {
    if (cloud) {
      await _db.collection('chats').doc(i.id).collection('messages').add({
        'from': email, 'text': text, 'at': FieldValue.serverTimestamp(), 'owner': i.owner, 'claimer': i.claimedBy,
      });
    } else {
      (chats[i.id] ??= []).add(Message(email, text, DateTime.now()));
      notifyListeners();
    }
  }
}

final store = Store();
