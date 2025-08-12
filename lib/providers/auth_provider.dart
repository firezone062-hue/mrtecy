import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  String? _doctorId;
  String? _doctorName;
  String? _specialty;
  String? _licenseNumber;

  bool get isAuthenticated => _isAuthenticated;
  String? get doctorId => _doctorId;
  String? get doctorName => _doctorName;
  String? get specialty => _specialty;
  String? get licenseNumber => _licenseNumber;

  AuthProvider() {
    _loadAuthState();
  }

  Future<void> _loadAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    _isAuthenticated = prefs.getBool('isAuthenticated') ?? false;
    _doctorId = prefs.getString('doctorId');
    _doctorName = prefs.getString('doctorName');
    _specialty = prefs.getString('specialty');
    _licenseNumber = prefs.getString('licenseNumber');
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    // Simulate authentication process
    // In a real app, this would call an authentication API
    
    if (email.isNotEmpty && password.isNotEmpty) {
      _isAuthenticated = true;
      _doctorId = 'doc_001';
      _doctorName = 'Dr. Sarah Johnson';
      _specialty = 'Internal Medicine';
      _licenseNumber = 'MD123456';
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isAuthenticated', true);
      await prefs.setString('doctorId', _doctorId!);
      await prefs.setString('doctorName', _doctorName!);
      await prefs.setString('specialty', _specialty!);
      await prefs.setString('licenseNumber', _licenseNumber!);
      
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    _doctorId = null;
    _doctorName = null;
    _specialty = null;
    _licenseNumber = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    
    notifyListeners();
  }

  Future<void> updateProfile({
    String? name,
    String? specialty,
    String? licenseNumber,
  }) async {
    if (name != null) _doctorName = name;
    if (specialty != null) _specialty = specialty;
    if (licenseNumber != null) _licenseNumber = licenseNumber;
    
    final prefs = await SharedPreferences.getInstance();
    if (_doctorName != null) await prefs.setString('doctorName', _doctorName!);
    if (_specialty != null) await prefs.setString('specialty', _specialty!);
    if (_licenseNumber != null) await prefs.setString('licenseNumber', _licenseNumber!);
    
    notifyListeners();
  }
}