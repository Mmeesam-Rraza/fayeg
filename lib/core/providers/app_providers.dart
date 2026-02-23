import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/app_database.dart';
import '../../data/repositories/class_repository_impl.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../data/repositories/student_repository_impl.dart';
import '../../domain/repositories/class_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/student_repository.dart';
import '../services/reset_service.dart';
import '../services/secure_pin_service.dart';
import '../services/backup_service.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

final classRepositoryProvider = Provider<ClassRepository>(
  (ref) => ClassRepositoryImpl(ref.read(appDatabaseProvider)),
);

final studentRepositoryProvider = Provider<StudentRepository>(
  (ref) => StudentRepositoryImpl(ref.read(appDatabaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryImpl(),
);

final securePinServiceProvider = Provider<SecurePinService>(
  (ref) => SecurePinService(),
);

final resetServiceProvider = Provider<ResetService>(
  (ref) => ResetService(
    ref.read(appDatabaseProvider),
    ref.read(securePinServiceProvider),
  ),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.read(appDatabaseProvider)),
);
