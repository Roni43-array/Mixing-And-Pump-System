import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../models/system_telemetry.dart';
import '../services/firebase_scada_service.dart';
import '../widgets/mixer_card.dart';
import '../widgets/pump_card.dart';
import '../widgets/simple_vfd_card.dart';

class DashboardScreen extends StatelessWidget {
  final FirebaseScadaService scadaService;

  const DashboardScreen({
    super.key,
    required this.scadaService,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SystemTelemetry>(
      stream: scadaService.telemetryStream,
      initialData: scadaService.currentState,
      builder: (context, snapshot) {
        final telemetry = snapshot.data ?? SystemTelemetry.initial();
        final mixer = telemetry.mixer;
        final mixer2 = telemetry.mixer2;
        final pump = telemetry.pump;
        final pump2 = telemetry.pump2;

        return CupertinoPageScaffold(
          backgroundColor: const Color(0xFF0F172A),
          navigationBar: CupertinoNavigationBar(
            backgroundColor: const Color(0xFF0F172A).withValues(alpha: 0.92),
            border: const Border(
              bottom: BorderSide(color: Color(0xFF1E293B), width: 1),
            ),
            middle: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipOval(
                  child: Image.asset(
                    'assets/icon/app_icon.png',
                    width: 28,
                    height: 28,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 8),
                const Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MIXING & PUMP SCADA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      'iOS Industrial Monitoring Panel',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF38BDF8).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.4),
                ),
              ),
              child: const Text(
                'MONITOR',
                style: TextStyle(
                  color: Color(0xFF38BDF8),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          child: SafeArea(
            child: DefaultTextStyle(
              style: const TextStyle(
                fontFamily: '.SF Pro Text',
                color: Colors.white,
              ),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
                children: [
                  // Banner Status Koneksi Firebase (Read-Only Monitoring)
                  _ConnectionStatusBar(
                    isFirebaseConnected: telemetry.isFirebaseConnected,
                  ),
                  const SizedBox(height: 16),

                  // Bagian 1: MIXER 1 Card (Monitoring Status, Arus, Frequency & Set Frequency)
                  MixerCard(mixer: mixer),
                  const SizedBox(height: 18),

                  // Bagian 2: MIXER 2 Card (Monitoring Status, Arus, Frequency & Set Frequency)
                  SimpleVfdCard(
                    title: 'UNIT MIXER 2',
                    subtitle: 'Monitoring Status, Arus & Frekuensi VFD',
                    icon: CupertinoIcons.slowmo,
                    activeColor: const Color(0xFF10B981),
                    unit: mixer2,
                  ),
                  const SizedBox(height: 18),

                  // Bagian 3: PUMP 1 Card (Monitoring Status, Ampere, Frequency, Pressure PV/SV & PID)
                  PumpCard(pump: pump),
                  const SizedBox(height: 18),

                  // Bagian 4: PUMP 2 Card (Monitoring Status, Arus, Frequency & Set Frequency)
                  SimpleVfdCard(
                    title: 'UNIT PUMP 2',
                    subtitle: 'Monitoring Status, Arus & Frekuensi VFD',
                    icon: CupertinoIcons.drop_fill,
                    activeColor: const Color(0xFF38BDF8),
                    unit: pump2,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ConnectionStatusBar extends StatelessWidget {
  final bool isFirebaseConnected;

  const _ConnectionStatusBar({
    required this.isFirebaseConnected,
  });

  @override
  Widget build(BuildContext context) {
    final Color dbColor = isFirebaseConnected
        ? const Color(0xFF10B981)
        : const Color(0xFFF59E0B);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: dbColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isFirebaseConnected
                      ? 'Firebase Realtime DB: Connected'
                      : 'Firebase Realtime DB: Connecting / Offline',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Mode Read-Only: Monitoring data real-time dari Firebase',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            CupertinoIcons.eye_fill,
            color: Color(0xFF38BDF8),
            size: 18,
          ),
        ],
      ),
    );
  }
}
