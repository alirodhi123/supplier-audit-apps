import 'package:get/get.dart';
import 'package:supplier_audit_apps/controllers/audit_detail_controller.dart';
import 'package:supplier_audit_apps/controllers/dashboard_controller.dart';
import 'package:supplier_audit_apps/controllers/improvement_controller.dart';
import 'package:supplier_audit_apps/controllers/login_controller.dart';
import 'package:supplier_audit_apps/controllers/questionnaire_controller.dart';
import 'package:supplier_audit_apps/views/detail_audit_list/dashboard_detail_audit_view.dart';
import 'package:supplier_audit_apps/views/bottom_nav_menu.dart';
import 'package:supplier_audit_apps/views/login_view.dart';

class RouteService {
  static const String login = "/login";
  static const String dashboard = "/dashboard";
  static const String auditDetail = "/audit_detail";

  static final views = [
    GetPage(
      name: login,
      page: () => LoginView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<LoginController>(() => LoginController());
      }),
    ),

    GetPage(
      name: dashboard,
      page: () => BottomNavMenu(),
      binding: BindingsBuilder(() {
        Get.lazyPut<DashboardController>(() => DashboardController());
        
      }),
    ),

    GetPage(
      name: auditDetail,
      page: () => const AuditDetailPage(),
      binding: BindingsBuilder(() {
        Get.put(AuditDetailController());
        Get.put(QuestionnaireController());
        Get.put(ImprovementIssuesController());
      }),
    ),



    
  ];
}