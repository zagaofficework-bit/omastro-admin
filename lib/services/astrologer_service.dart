import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/config/app_config.dart';
import '../models/astrologer_model.dart';
import '../data/sample_astrologers.dart';

class AstrologerService {
  static final AstrologerService _instance = AstrologerService._internal();
  factory AstrologerService() => _instance;
  AstrologerService._internal();

  http.Client httpClient = http.Client();

  bool get _isSupabaseReady {
    try {
      return AppConfig.isConfigured && Supabase.instance.isInitialized;
    } catch (_) {
      return false;
    }
  }

  SupabaseClient? get _client => _isSupabaseReady ? Supabase.instance.client : null;

  /// Fetch all astrologers from Supabase database table (joined with profiles for email)
  Future<List<AstrologerModel>> fetchAstrologers() async {
    try {
      final client = _client;
      if (client == null) {
        return SampleAstrologers.initialList;
      }

      final response = await client
          .from('astrologers')
          .select('*, profiles(email)')
          .order('name', ascending: true);

      final List<dynamic> data = response as List<dynamic>;
      if (data.isEmpty) {
        return SampleAstrologers.initialList;
      }

      return data.map((json) => AstrologerModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('[AstrologerService] Error fetching from Supabase: $e');
      return SampleAstrologers.initialList;
    }
  }

  /// Direct Astrologer Registration without Edge Function:
  /// 1. Firebase Auth user creation via official Google Identity REST API
  /// 2. Supabase Auth user creation via direct Supabase Auth REST API (no PKCE storage issues)
  /// 3. Upsert into public.profiles
  /// 4. Upsert into public.astrologers (without 'email' column to match database schema)
  Future<AstrologerModel> registerAstrologer({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanName = name.trim().isNotEmpty ? name.trim() : cleanEmail.split('@').first;

    // --- STEP 1: Firebase Auth User Creation ---
    debugPrint('[AstrologerService] Step 1: Creating/Verifying user in Firebase Auth for $cleanEmail');
    final firebaseUid = await _createOrGetFirebaseUser(
      email: cleanEmail,
      password: password,
      displayName: cleanName,
    );
    debugPrint('[AstrologerService] Firebase UID: $firebaseUid');

    // --- STEP 2: Supabase Auth User Creation (via REST) ---
    debugPrint('[AstrologerService] Step 2: Creating/Verifying user in Supabase Auth');
    final supaUserId = await _createOrGetSupabaseUser(
      email: cleanEmail,
      password: password,
      name: cleanName,
    );
    debugPrint('[AstrologerService] Supabase User ID: $supaUserId');

    final client = _client;
    if (client == null) {
      debugPrint('[AstrologerService] Test/offline mode: Supabase instance not initialized, returning model.');
      return AstrologerModel(
        id: supaUserId,
        email: cleanEmail,
        name: cleanName,
        firebaseUid: firebaseUid,
        initialPassword: password,
      );
    }

    // --- STEP 3: Upsert public.profiles ---
    debugPrint('[AstrologerService] Step 3: Upserting public.profiles');
    await client.from('profiles').upsert({
      'id': supaUserId,
      'email': cleanEmail,
      'full_name': cleanName,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });

    // --- STEP 4: Insert Zero-State row into public.astrologers (without 'email' column) ---
    debugPrint('[AstrologerService] Step 4: Inserting zero-state record into public.astrologers');
    await client.from('astrologers').upsert({
      'id': supaUserId,
      'firebase_uid': firebaseUid,
      'name': cleanName,
      'bio': '', // Zero-state: triggers in-app onboarding in OmAstro app!
      'experience_years': 0,
      'languages': <String>[],
      'skills': <String>[],
      'categories': <String>[],
      'chat_rate': 0.0,
      'call_rate': 0.0,
      'video_rate': 0.0,
      'price_per_minute': 0.0,
      'rating': 5.0,
      'reviews_count': 0,
      'total_minutes_consulted': 0,
      'is_online': false,
    });

    return AstrologerModel(
      id: supaUserId,
      email: cleanEmail,
      name: cleanName,
      firebaseUid: firebaseUid,
      bio: '',
      experienceYears: 0,
      chatRate: 0.0,
      callRate: 0.0,
      videoRate: 0.0,
      pricePerMinute: 0.0,
      rating: 5.0,
      reviewsCount: 0,
      totalMinutesConsulted: 0,
      initialPassword: password,
    );
  }

  /// Create or retrieve user in Firebase Auth directly using Google Identity Toolkit REST API
  Future<String> _createOrGetFirebaseUser({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final signUpUrl = Uri.parse(
      'https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=${AppConfig.firebaseApiKey}',
    );

    final res = await httpClient.post(
      signUpUrl,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'returnSecureToken': true,
      }),
    );

    final Map<String, dynamic> data = jsonDecode(res.body);

    if (res.statusCode == 200) {
      final String firebaseUid = data['localId']?.toString() ?? '';
      final String idToken = data['idToken']?.toString() ?? '';

      // Update Display Name in Firebase
      if (idToken.isNotEmpty && displayName.isNotEmpty) {
        try {
          final updateUrl = Uri.parse(
            'https://identitytoolkit.googleapis.com/v1/accounts:update?key=${AppConfig.firebaseApiKey}',
          );
          await httpClient.post(
            updateUrl,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'idToken': idToken,
              'displayName': displayName,
              'returnSecureToken': false,
            }),
          );
        } catch (_) {}
      }

      return firebaseUid;
    }

    // Handle existing email in Firebase: fetch UID via signInWithPassword
    final errorMap = data['error'] as Map<String, dynamic>?;
    final message = errorMap?['message']?.toString() ?? '';

    if (message.contains('EMAIL_EXISTS')) {
      debugPrint('[AstrologerService] Email already exists in Firebase, retrieving UID...');
      final signInUrl = Uri.parse(
        'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${AppConfig.firebaseApiKey}',
      );
      final signInRes = await httpClient.post(
        signInUrl,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'returnSecureToken': true,
        }),
      );

      final signInData = jsonDecode(signInRes.body);
      if (signInRes.statusCode == 200) {
        return signInData['localId']?.toString() ?? '';
      }
      throw Exception('This email is already in Firebase. Please ensure password matches or use a new email.');
    }

    throw Exception('Firebase Auth error: $message');
  }

  /// Create or retrieve user in Supabase Auth directly via REST API (avoids PKCE storage errors on Web)
  Future<String> _createOrGetSupabaseUser({
    required String email,
    required String password,
    required String name,
  }) async {
    final supaSignUpUrl = Uri.parse('${AppConfig.supabaseUrl}/auth/v1/signup');

    final res = await httpClient.post(
      supaSignUpUrl,
      headers: {
        'apikey': AppConfig.supabaseAnonKey,
        'Authorization': 'Bearer ${AppConfig.supabaseAnonKey}',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
        'data': {
          'full_name': name,
          'role': 'astrologer',
        },
      }),
    );

    final data = jsonDecode(res.body);

    if (res.statusCode == 200 || res.statusCode == 201) {
      final userObj = data['user'] as Map<String, dynamic>? ?? data as Map<String, dynamic>;
      final id = userObj['id']?.toString() ?? '';
      if (id.isNotEmpty) return id;
    }

    // If user already exists in Supabase Auth, check public.profiles
    final client = _client ?? SupabaseClient(AppConfig.supabaseUrl, AppConfig.supabaseAnonKey);
    final existingProfile = await client
        .from('profiles')
        .select('id')
        .eq('email', email)
        .maybeSingle();

    if (existingProfile != null && existingProfile['id'] != null) {
      return existingProfile['id'].toString();
    }

    final errorMsg = data is Map ? (data['msg'] ?? data['message'] ?? data['error_description']) : null;
    throw Exception(errorMsg ?? 'Failed to create user in Supabase Auth (HTTP ${res.statusCode})');
  }
}
