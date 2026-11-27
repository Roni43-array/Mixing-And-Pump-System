import 'package:flutter_test/flutter_test.dart';
import 'package:mixing_pump_ios_scada/main.dart';
import 'package:mixing_pump_ios_scada/services/firebase_scada_service.dart';

void main() {
  testWidgets('Menampilkan halaman monitoring Mixer dan Pump (Read-Only)',
      (WidgetTester tester) async {
    final service = FirebaseScadaService();
    await service.initialize();

    await tester.pumpWidget(MixingPumpIosApp(scadaService: service));

    expect(find.text('UNIT MIXER AGITATOR'), findsOneWidget);
    expect(find.text('UNIT MIXER 2'), findsOneWidget);
    expect(find.text('UNIT TRANSFER PUMP & PID'), findsOneWidget);
    expect(find.text('UNIT PUMP 2'), findsOneWidget);
    expect(find.text('PRESSURE MONITOR (PV vs SV)'), findsOneWidget);
    expect(find.text('PID CONTROLLER MONITOR'), findsOneWidget);

    service.dispose();
  });
}
