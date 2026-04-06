import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:marionette_flutter/marionette_flutter.dart';
import 'package:provider/provider.dart';

import 'constants/app_colors.dart';
import 'constants/app_spacing.dart';
import 'constants/app_routes.dart';
import 'constants/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/user_provider.dart';
import 'providers/vehicle_provider.dart';
import 'providers/warehouse_provider.dart';
import 'providers/shipment_provider.dart';
import 'providers/assignment_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/invoice_provider.dart';
import 'providers/driver_earning_provider.dart';
import 'providers/audit_log_provider.dart';
import 'services/user_service.dart';
import 'services/vehicle_service.dart';
import 'services/warehouse_service.dart';
import 'services/shipment_service.dart';
import 'services/assignment_service.dart';
import 'services/supabase_service.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_assignments_screen.dart';
import 'screens/admin/admin_shipments_screen.dart';
import 'screens/admin/user_management_screen.dart';
import 'screens/admin/vehicle_management_screen.dart';
import 'screens/admin/warehouse_management_screen.dart';
import 'screens/admin/admin_reports_screen.dart';
import 'screens/admin/admin_audit_logs_screen.dart';
import 'screens/driver/driver_dashboard_screen.dart';
import 'screens/driver/current_assignment_screen.dart';
import 'screens/driver/assignment_history_screen.dart';
import 'screens/driver/driver_earnings_screen.dart';
import 'screens/staff/staff_dashboard_screen.dart';
import 'screens/staff/shipment_entry_screen.dart';
import 'screens/staff/warehouse_inventory_screen.dart';
import 'screens/staff/staff_assignments_screen.dart';
import 'screens/staff/staff_package_details_screen.dart';
import 'screens/customer/customer_dashboard_screen.dart';
import 'screens/customer/my_shipments_screen.dart';
import 'screens/customer/track_shipment_screen.dart';
import 'screens/customer/customer_invoices_screen.dart';
import 'screens/common/settings_screen.dart';

void main() async {
  // WidgetsFlutterBinding is automatically initialized in Flutter web
  
  // Initialize Marionette only in debug mode (wrap in try to handle if already initialized)
  if (kDebugMode) {
    try {
      MarionetteBinding.ensureInitialized();
    } catch (e) {
      debugPrint('Marionette initialization skipped: $e');
    }
  }

  // Initialize Supabase client with environment variables from web
  await SupabaseService.initialize(
    url: 'http://localhost:54321',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider(UserService())),
        ChangeNotifierProvider(create: (_) => VehicleProvider(VehicleService())),
        ChangeNotifierProvider(create: (_) => WarehouseProvider(WarehouseService())),
        ChangeNotifierProvider(create: (_) => ShipmentProvider(ShipmentService())),
        ChangeNotifierProvider(create: (_) => AssignmentProvider(AssignmentService())),
        ChangeNotifierProvider(create: (_) => NotificationProvider(SupabaseService.client)),
        ChangeNotifierProvider(create: (_) => InvoiceProvider(SupabaseService.client)),
        ChangeNotifierProvider(create: (_) => DriverEarningProvider(SupabaseService.client)),
        ChangeNotifierProvider(create: (_) => AuditLogProvider(SupabaseService.client)),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Shipment12',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const SplashScreen(),
            routes: {
              AppRoutes.login: (context) => const LoginScreen(),
              AppRoutes.register: (context) => const RegisterScreen(),
              // Admin Routes
              AppRoutes.adminDashboard: (context) => const AdminDashboardScreen(),
              AppRoutes.userManagement: (context) => UserManagementScreen(),
              AppRoutes.vehicleManagement: (context) => VehicleManagementScreen(),
              AppRoutes.warehouseManagement: (context) => WarehouseManagementScreen(),
              AppRoutes.adminShipments: (context) => AdminShipmentsScreen(),
              AppRoutes.adminAssignments: (context) => AdminAssignmentsScreen(),
              AppRoutes.adminReports: (context) => const AdminReportsScreen(),
              AppRoutes.adminAuditLogs: (context) => const AdminAuditLogsScreen(),
              // Driver Routes
              AppRoutes.driverDashboard: (context) => const DriverDashboardScreen(),
              AppRoutes.currentAssignment: (context) => const CurrentAssignmentScreen(shipmentId: ''),
              AppRoutes.assignmentHistory: (context) => AssignmentHistoryScreen(),
              AppRoutes.driverEarnings: (context) => const DriverEarningsScreen(),
              // Staff Routes
              AppRoutes.staffDashboard: (context) => const StaffDashboardScreen(),
              AppRoutes.shipmentEntry: (context) => ShipmentEntryScreen(),
              AppRoutes.warehouseInventory: (context) => WarehouseInventoryScreen(),
              AppRoutes.staffAssignments: (context) => StaffAssignmentsScreen(),
              AppRoutes.staffPackageDetails: (context) => const StaffPackageDetailsScreen(),
              // Customer Routes
              AppRoutes.customerDashboard: (context) => const CustomerDashboardScreen(),
              AppRoutes.myShipments: (context) => MyShipmentsScreen(),
              AppRoutes.customerInvoices: (context) => const CustomerInvoicesScreen(),
              AppRoutes.trackShipment: (context) {
                final shipmentId = ModalRoute.of(context)?.settings.arguments as String?;
                return CustomerTrackShipmentScreen(shipmentId: shipmentId ?? '');
              },
              // Common Routes
              AppRoutes.settings: (context) => const SettingsScreen(),
            },
          );
        },
      ),
    );
  }
}
