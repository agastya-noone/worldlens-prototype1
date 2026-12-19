import 'package:backend_server/src/generated/serverpod.dart';
import 'package:backend_server/src/venues/worldlens_seed.dart';

/// Idempotent CLI seed runner for WorldLens canonical venues and verified events.
///
/// Usage from `backend/backend_server`:
///   `dart run bin/seed.dart --mode development`
///   `dart run bin/seed.dart --mode production`
Future<void> main(List<String> args) async {
  final pod = Serverpod(args);
  final session = await pod.createSession();
  try {
    await WorldLensSeed.run(session);
  } finally {
    await session.close();
    await pod.shutdown();
  }
}
