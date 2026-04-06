// lib/constants/app_routes.dart

/// Defines all named routes for navigation within the application.
class AppRoutes {
  // Splash and Auth Routes
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';

  // Common Routes
  static const String settings = '/settings';

  // Admin Routes
  static const String adminDashboard = '/admin/dashboard';
  static const String userManagement = '/admin/users';
  static const String vehicleManagement = '/admin/vehicles';
  static const String warehouseManagement = '/admin/warehouses';
  static const String adminShipments = '/admin/shipments';
  static const String adminAssignments = '/admin/assignments';
  static const String adminReports = '/admin/reports';
  static const String adminAuditLogs = '/admin/audit-logs';

  // Driver Routes
  static const String driverDashboard = '/driver/dashboard';
  static const String currentAssignment = '/driver/current-assignment';
  static const String assignmentHistory = '/driver/assignment-history';
  static const String driverEarnings = '/driver/earnings';

  // Staff Routes
  static const String staffDashboard = '/staff/dashboard';
  static const String shipmentEntry = '/staff/shipment-entry';
  static const String warehouseInventory = '/staff/warehouse-inventory';
  static const String staffAssignments = '/staff/assignments';
  static const String staffPackageDetails = '/staff/package-details';

  // Customer Routes
  static const String customerDashboard = '/customer/dashboard';
  static const String myShipments = '/customer/my-shipments';
  static const String trackShipment = '/customer/track-shipment';
  static const String customerInvoices = '/customer/invoices';
}
