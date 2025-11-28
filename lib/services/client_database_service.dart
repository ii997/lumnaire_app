import 'package:flutter/material.dart';
import 'package:lumnaire_app/models/client_model.dart';
import 'package:lumnaire_app/services/supabase_service.dart';

class ClientDatabaseService {
  final SupabaseService _supabaseService;

  ClientDatabaseService(this._supabaseService);

  /// Sync Supabase auth user to clients table
  /// Creates record if doesn't exist, updates if it does
  Future<ClientModel?> syncUser() async {
    try {
      final client = _supabaseService.client;
      final user = client.auth.currentUser;

      if (user == null) {
        debugPrint('⚠️ No authenticated user to sync');
        return null;
      }

      // Extract user metadata
      final metadata = user.userMetadata ?? {};
      final email = user.email;
      final firstName = metadata['first_name'] as String?;
      final lastName = metadata['last_name'] as String?;
      final avatarUrl = metadata['avatar_url'] as String?;

      // Check if user already exists
      final existing = await client
          .from('clients')
          .select()
          .eq('supabase_user_id', user.id)
          .maybeSingle();

      if (existing != null) {
        // User exists, update their info
        final updated = await client
            .from('clients')
            .update({
              'email': email,
              'first_name': firstName,
              'last_name': lastName,
              'avatar_url': avatarUrl,
            })
            .eq('supabase_user_id', user.id)
            .select()
            .single();

        debugPrint('✅ Updated existing client: ${user.id}');
        return ClientModel.fromJson(updated);
      } else {
        // User doesn't exist, create new record
        final created = await client
            .from('clients')
            .insert({
              'supabase_user_id': user.id,
              'email': email,
              'first_name': firstName,
              'last_name': lastName,
              'avatar_url': avatarUrl,
            })
            .select()
            .single();

        debugPrint('✅ Created new client: ${user.id}');
        return ClientModel.fromJson(created);
      }
    } catch (e) {
      debugPrint('❌ Error syncing user to Supabase: $e');
      return null;
    }
  }

  /// Get current user's client record
  Future<ClientModel?> getCurrentClient() async {
    try {
      final client = _supabaseService.client;
      final user = client.auth.currentUser;

      if (user == null) {
        debugPrint('⚠️ No authenticated user');
        return null;
      }

      final response = await client
          .from('clients')
          .select()
          .eq('supabase_user_id', user.id)
          .single();

      return ClientModel.fromJson(response);
    } catch (e) {
      debugPrint('❌ Error fetching current client: $e');
      return null;
    }
  }

  /// Update client profile
  Future<ClientModel?> updateProfile({
    String? firstName,
    String? lastName,
    String? avatarUrl,
  }) async {
    try {
      final client = _supabaseService.client;
      final user = client.auth.currentUser;

      if (user == null) {
        debugPrint('⚠️ No authenticated user');
        return null;
      }

      final updates = <String, dynamic>{};
      if (firstName != null) updates['first_name'] = firstName;
      if (lastName != null) updates['last_name'] = lastName;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

      if (updates.isEmpty) {
        debugPrint('⚠️ No updates provided');
        return getCurrentClient();
      }

      final updated = await client
          .from('clients')
          .update(updates)
          .eq('supabase_user_id', user.id)
          .select()
          .single();

      debugPrint('✅ Updated client profile');
      return ClientModel.fromJson(updated);
    } catch (e) {
      debugPrint('❌ Error updating client profile: $e');
      return null;
    }
  }
}
