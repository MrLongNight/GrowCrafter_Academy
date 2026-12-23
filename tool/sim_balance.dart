import 'dart:io';

import 'package:growcrafter_academy/core/sim/balance/sim_balance_harness.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';

void main() {
  final source = File('game_assets/runtime/data/strains.json')
      .readAsStringSync();
  final catalog = StrainCatalog.fromJsonString(source);
  final report = SimBalanceHarness.run(
    catalog: catalog,
    seedCount: 200,
    strategies: BalanceStrategy.values,
  );
  File('docs/quality/balance_report.md').writeAsStringSync(report);
  stdout.writeln('Wrote docs/quality/balance_report.md');
}
