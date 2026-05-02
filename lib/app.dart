
import 'package:flutter/material.dart';
import 'package:flutter_firebase_note_app/route/route_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/utils/constants/app_sizer.dart';
import 'core/utils/constants/app_sizes.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    AppSizes().init(context);

    return Sizer(
        builder: (context, orientation, deviceType) {
          return MaterialApp.router(
            title: 'Firebase Note App',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF6C63FF),
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            routerConfig: router,
          );
        }
    );
  }
}