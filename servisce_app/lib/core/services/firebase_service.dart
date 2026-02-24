// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../models/user_model.dart';
import '../../models/route_model.dart';
import '../../models/stop_model.dart';

class FirebaseService {
  // final FirebaseAuth _auth = FirebaseAuth.instance;
  // final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Current User
  // User? get currentUser => _auth.currentUser;

  // Kullanıcı kayıt
  // Future<UserCredential> registerUser({
  //   required String email,
  //   required String password,
  //   required String name,
  //   required String phone,
  // }) async {
  //   final credential = await _auth.createUserWithEmailAndPassword(
  //     email: email,
  //     password: password,
  //   );

  //   final userModel = UserModel(
  //     id: credential.user!.uid,
  //     name: name,
  //     email: email,
  //     phone: phone,
  //     createdAt: DateTime.now(),
  //     updatedAt: DateTime.now(),
  //   );

  //   await _firestore
  //       .collection('users')
  //       .doc(credential.user!.uid)
  //       .set(userModel.toMap());

  //   return credential;
  // }

  // Kullanıcı girişi
  // Future<UserCredential> loginUser({
  //   required String email,
  //   required String password,
  // }) async {
  //   return await _auth.signInWithEmailAndPassword(
  //     email: email,
  //     password: password,
  //   );
  // }

  // Çıkış Yap
  Future<void> signOut() async {
    // await _auth.signOut();
  }

  // Kullanıcı Bilgilerini Getir
  Future<UserModel?> getUserData(String userId) async {
    // final doc = await _firestore.collection('users').doc(userId).get();
    // if (doc.exists) {
    //   return UserModel.fromFirestore(doc);
    // }
    return null;
  }

  // Güzergahları getir
  Stream<List<RouteModel>> getUserRoutes(String userId) {
    // return _firestore
    //     .collection('routes')
    //     .where('userId', isEqualTo: userId)
    //     .orderBy('order')
    //     .snapshots()
    //     .map(
    //       (snapshot) => snapshot.docs
    //           .map((doc) => RouteModel.fromFirestore(doc))
    //           .toList(),
    //     );
    return Stream.value([]);
  }

  // Güzergah kaydet
  Future<String> saveRoute(RouteModel route) async {
    // final docRef = _firestore
    //     .collection('routes')
    //     .doc(route.id.isNotEmpty ? route.id : null);
    // final routeId = docRef.id;

    // // ID boş geldiyse yeni ID ile güncelle
    // Map<String, dynamic> routeData = route.toMap();
    // if (route.id.isEmpty) {
    //   routeData['routeId'] = routeId;
    // }

    // await docRef.set(routeData);
    // return routeId;
    return 'mock_route_id';
  }

  // Route sil
  Future<void> deleteRoute(String routeId) async {
    // await _firestore.collection('routes').doc(routeId).delete();
  }

  // Durakları getir
  Future<List<StopModel>> getRouteStops(String routeId) async {
    // final snapshot = await _firestore
    //     .collection('routes')
    //     .doc(routeId)
    //     .collection('stops')
    //     .orderBy('order')
    //     .get();

    // return snapshot.docs.map((doc) => StopModel.fromFirestore(doc)).toList();
    return [];
  }

  // Durakları kaydet (Batch write)
  Future<void> saveRouteStops(String routeId, List<StopModel> stops) async {
    // final batch = _firestore.batch();
    // final routeRef = _firestore.collection('routes').doc(routeId);

    // // Önce eski durakları sil (veya update mantığı kurulabilir ama overwrite daha temiz)
    // // Not: Subcollection silmek için cloud function gerekir veya tek tek silinir.
    // // MVP için overwrite yapıyoruz, eski durak ID'leri kullanılıyorsa update edilir.

    // for (var stop in stops) {
    //   final stopRef = routeRef
    //       .collection('stops')
    //       .doc(stop.id.isNotEmpty ? stop.id : null);
    //   Map<String, dynamic> stopData = stop.toMap();
    //   if (stop.id.isEmpty) {
    //     stopData['stopId'] = stopRef.id;
    //   }
    //   stopData['routeId'] = routeId; // routeId'yi garantiye al
    //   batch.set(stopRef, stopData);
    // }

    // await batch.commit();
  }

  // Active session oluştur
  Future<String> createActiveSession({
    required String userId,
    required String routeId,
    List<String>? temporarySkippedStops,
  }) async {
    final sessionId = const Uuid().v4();

    // await _firestore.collection('activeSessions').doc(sessionId).set({
    //   'sessionId': sessionId,
    //   'userId': userId,
    //   'routeId': routeId,
    //   'startTime': FieldValue.serverTimestamp(),
    //   'currentStopIndex': 0,
    //   'completedStops': [],
    //   'temporarySkippedStops': temporarySkippedStops ?? [],
    //   'isActive': true,
    //   'createdAt': FieldValue.serverTimestamp(),
    // });

    return sessionId;
  }

  // Session güncelle (konum vs)
  Future<void> updateSessionLocation(
    String sessionId,
    double lat,
    double lng,
  ) async {
    // await _firestore.collection('activeSessions').doc(sessionId).update({
    //   'lastLocation': {
    //     'latitude': lat,
    //     'longitude': lng,
    //     'timestamp': FieldValue.serverTimestamp(),
    //   },
    //   'updatedAt': FieldValue.serverTimestamp(),
    // });
  }

  // Durak durumunu güncelle
  Future<void> updateStopStatus(
    String sessionId,
    String stopId,
    String status,
  ) async {
    // await _firestore.collection('activeSessions').doc(sessionId).update({
    //   'completedStops': FieldValue.arrayUnion([
    //     {
    //       'stopId': stopId,
    //       'status': status,
    //       'timestamp': DateTime.now()
    //           .toIso8601String(), // Server timestamp array içinde sorun olabilir, string tutalım
    //     },
    //   ]),
    // });
  }

  // Session bitir
  Future<void> endSession(String sessionId) async {
    // await _firestore.collection('activeSessions').doc(sessionId).update({
    //   'isActive': false,
    //   'endTime': FieldValue.serverTimestamp(),
    // });
  }
}
