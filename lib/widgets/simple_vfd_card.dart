import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../models/system_telemetry.dart';

/// Kartu MONITORING (Read-Only) untuk Mixer 2 dan Pump 2:
/// Menampilkan Status, Monitoring Arus (A), Monitoring Frequency Aktual (Hz),
/// Set Frequency VFD (Hz), dan Status Command tanpa tombol kontrol dari HP.
class SimpleVfdCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color activeColor;
  final SimpleVfdUnitTelemetry unit;

  const SimpleVfdCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.activeColor,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final bool isRunning = unit.isRunning;
    final Color statusColor = isRunning ? activeColor : const Color(0xFF64748B);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isRunning
              ? activeColor.withValues(alpha: 0.45)
              : const Color(0xFF334155),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Unit
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: statusColor,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              _SimpleStatusBadge(
                isRunning: isRunning,
                activeColor: activeColor,
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Baris Monitoring Arus (Current) & Monitoring Frequency (Hz)
          Row(
            children: [
              Expanded(
                child: _SimpleMetricTile(
                  label: 'Arus (Current)',
                  value: unit.currentAmpere.toStringAsFixed(2),
                  unit: 'A',
                  icon: CupertinoIcons.bolt_fill,
                  accentColor: const Color(0xFFF59E0B),
                  progress: (unit.currentAmpere / 20.0).clamp(0.0, 1.0),
                  maxLabel: 'Maks 20.0 A',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SimpleMetricTile(
                  label: 'Frequency Aktual',
                  value: unit.frequencyHz.toStringAsFixed(1),
                  unit: 'Hz',
                  icon: CupertinoIcons.waveform_path_ecg,
                  accentColor: const Color(0xFF38BDF8),
                  progress: (unit.frequencyHz / 50.0).clamp(0.0, 1.0),
                  maxLabel: 'Rated 50.0 Hz',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Panel Monitoring Set Frequency VFD & Status Command (Read-Only)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        CupertinoIcons.speedometer,
                        size: 16,
                        color: Color(0xFF38BDF8),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Set Frequency VFD',
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${unit.setFrequencyHz.toStringAsFixed(1)} Hz',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: const Color(0xFF334155),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        isRunning
                            ? CupertinoIcons.checkmark_circle_fill
                            : CupertinoIcons.pause_circle_fill,
                        size: 16,
                        color: statusColor,
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Status Command',
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            unit.command.toUpperCase(),
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SimpleMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color accentColor;
  final double progress;
  final String maxLabel;

  const _SimpleMetricTile({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.accentColor,
    required this.progress,
    required this.maxLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: accentColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: TextStyle(
                  color: accentColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFF1E293B),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            maxLabel,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _SimpleStatusBadge extends StatelessWidget {
  final bool isRunning;
  final Color activeColor;

  const _SimpleStatusBadge({
    required this.isRunning,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = isRunning ? activeColor : const Color(0xFF94A3B8);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            isRunning ? 'RUNNING' : 'STOPPED',
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
