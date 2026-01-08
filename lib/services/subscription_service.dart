import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SubscriptionService {
  static const String _keyEmail = 'user_email';
  static const String _keyIsPremium = 'is_premium';
  static const String _keyExpirationDate = 'expiration_date';
  static const String _keyLastChecked = 'last_checked';
  
  static const String apiUrl = 'https://margo-studios.web.app/api/check-member';

  // Check if user has premium access
  Future<bool> isPremiumUser() async {
    final prefs = await SharedPreferences.getInstance();
    final isPremium = prefs.getBool(_keyIsPremium) ?? false;
    
    if (!isPremium) return false;
    
    // Check if membership has expired
    final expirationString = prefs.getString(_keyExpirationDate);
    if (expirationString == null) return false;
    
    final expiration = DateTime.parse(expirationString);
    final now = DateTime.now();
    
    // If expired, return false
    if (now.isAfter(expiration)) {
      return false;
    }
    
    return true;
  }

  // Verify email with server (only called once per year)
  Future<Map<String, dynamic>> verifyEmail(String email) async {
    try {
      final response = await http.get(
        Uri.parse('$apiUrl?email=${Uri.encodeComponent(email)}'),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['is_member'] == true) {
          // Save to local storage
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_keyEmail, email);
          await prefs.setBool(_keyIsPremium, true);
          await prefs.setString(_keyExpirationDate, data['expires']);
          await prefs.setString(_keyLastChecked, DateTime.now().toIso8601String());
          
          return {
            'success': true,
            'message': 'Account verified successfully!',
            'expires': data['expires'],
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'No active subscription found. Subscribe at margostudios.com',
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Unable to verify account. Please check your internet connection.',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error. Please try again.',
      };
    }
  }

  // Get stored email
  Future<String?> getStoredEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyEmail);
  }

  // Get expiration date
  Future<DateTime?> getExpirationDate() async {
    final prefs = await SharedPreferences.getInstance();
    final expirationString = prefs.getString(_keyExpirationDate);
    if (expirationString == null) return null;
    return DateTime.parse(expirationString);
  }

  // Sign out
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyEmail);
    await prefs.remove(_keyIsPremium);
    await prefs.remove(_keyExpirationDate);
    await prefs.remove(_keyLastChecked);
  }

  // Check if needs reverification (expired or never checked)
  Future<bool> needsReverification() async {
    final isPremium = await isPremiumUser();
    if (!isPremium) return true;
    
    final prefs = await SharedPreferences.getInstance();
    final expirationString = prefs.getString(_keyExpirationDate);
    if (expirationString == null) return true;
    
    final expiration = DateTime.parse(expirationString);
    final now = DateTime.now();
    
    return now.isAfter(expiration);
  }
}
