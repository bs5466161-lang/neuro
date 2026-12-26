import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  Future<Map<Permission, PermissionStatus>> requestAllCorePermissions() async {
    return await [
      Permission.microphone,
      Permission.contacts,
      Permission.camera,
      Permission.notification,
      Permission.phone,
      Permission.locationWhenInUse,
      Permission.calendarFullAccess,
    ].request();
  }
}
