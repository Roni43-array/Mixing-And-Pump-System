import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/system_telemetry.dart';

/// Service khusus MONITORING (Read-Only) dari Firebase Realtime Database.
/// Semua alamat node (mixing_pump_system, mixer, mixer_2, pump, pump_2) tetap sama
/// tanpa melakukan penulisan/kontrol dari HP.
class FirebaseScadaService {
  static const String rootPath = 'mixing_pump_system';
  static const String databaseUrl =
      'https://mixing-and-pump-system-default-rtdb.asia-southeast1.firebasedatabase.app';

  static const FirebaseOptions _firebaseOptions = FirebaseOptions(
    apiKey: 'AIzaSyBrxZoMMi5snKq983FHICH4KCX_pWFA8Bk',
    appId: '1:81304669213:ios:55d9f11d2693e6fbe1caf4',
    messagingSenderId: '81304669213',
    projectId: 'mixing-and-pump-system',
    storageBucket: 'mixing-and-pump-system.firebasestorage.app',
    iosBundleId: 'com.antigravity.mixingPumpIosScada',
    databaseURL: databaseUrl,
  );

  final StreamController<SystemTelemetry> _controller =
      StreamController<SystemTelemetry>.broadcast();

  SystemTelemetry _state = SystemTelemetry.initial().copyWith(
    isSimulationActive: false,
  );
  DatabaseReference? _dbRef;
  StreamSubscription<DatabaseEvent>? _dbSubscription;

  Stream<SystemTelemetry> get telemetryStream => _controller.stream;
  SystemTelemetry get currentState => _state;

  /// Inisialisasi koneksi monitoring ke Firebase Realtime Database (Read-Only).
  Future<void> initialize() async {
    bool firebaseReady = false;
    try {
      FirebaseApp app;
      if (Firebase.apps.isEmpty) {
        app = await Firebase.initializeApp(options: _firebaseOptions);
      } else {
        app = Firebase.app();
      }
      _dbRef = FirebaseDatabase.instanceFor(
        app: app,
        databaseURL: databaseUrl,
      ).ref(rootPath);
      firebaseReady = true;
    } catch (_) {
      firebaseReady = false;
    }

    _state = _state.copyWith(
      isFirebaseConnected: firebaseReady,
      isSimulationActive: false,
    );
    _emit(_state);

    if (firebaseReady && _dbRef != null) {
      _listenToFirebase();
    }
  }

  void _listenToFirebase() {
    _dbSubscription?.cancel();
    _dbSubscription = _dbRef!.onValue.listen(
      (DatabaseEvent event) {
        final data = event.snapshot.value;
        if (data is Map) {
          _state = SystemTelemetry.fromFirebaseMap(
            data,
            isFirebaseConnected: true,
            isSimulationActive: false,
          );
          _emit(_state);
        } else {
          _state = _state.copyWith(
            isFirebaseConnected: true,
            isSimulationActive: false,
          );
          _emit(_state);
        }
      },
      onError: (_) {
        _state = _state.copyWith(
          isFirebaseConnected: false,
          isSimulationActive: false,
        );
        _emit(_state);
      },
    );
  }

  void _emit(SystemTelemetry telemetry) {
    if (!_controller.isClosed) {
      _controller.add(telemetry);
    }
  }

  void dispose() {
    _dbSubscription?.cancel();
    _controller.close();
  }
}
