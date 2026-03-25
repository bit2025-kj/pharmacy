import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/network/dio_client.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'package:intl/date_symbol_data_local.dart';

void main(
  
) async {
  WidgetsFlutterBinding.ensureInitialized();
  await DioClient.init();
  await initializeDateFormatting('fr_FR', null);
  runApp(const ProviderScope(child: PharmacyManagerApp()));
}

class PharmacyManagerApp extends ConsumerWidget {
  const PharmacyManagerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'PharmacyManager BF',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
