import 'package:flutter/material.dart';
import 'package:supplier_audit_apps/controllers/session_controller.dart';
import 'package:supplier_audit_apps/services/route_service.dart';
import 'package:supplier_audit_apps/services/session_service.dart';
import 'package:get/get.dart';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       debugShowCheckedModeBanner: false,e
//       home: LoginView(),
//     );
//   }
// }



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Get.putAsync<PrefsService>(
    () async => await PrefsService().init(),
  );

  final sessionController = Get.put(SessionController());
  await sessionController.init();

  runApp(MainApp(
    isLoggedIn: sessionController.isLoggedIn,
  ));
}



class MainApp extends StatelessWidget {
  final bool isLoggedIn;

  const MainApp({
    super.key,
    required this.isLoggedIn,
  });

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      defaultTransition: Transition.noTransition,
      transitionDuration: Duration.zero,
      title: 'Odoo App',
      initialRoute:
          isLoggedIn ? RouteService.dashboard : RouteService.login,
      getPages: RouteService.views,
    );
  }
}
