import 'package:flutter/material.dart';
import 'package:lumnaire_app/models/developer_model.dart';
import 'package:lumnaire_app/services/supabase_service.dart';

/// Service for database operations on developers table
class DeveloperDatabaseService {
  final SupabaseService _supabaseService;

  DeveloperDatabaseService(this._supabaseService);

  /// Fetch all developers (authenticated)
  Future<List<DeveloperModel>> fetchDevelopers() async {
    try {
      final client = _supabaseService.client;

      final response = await client
          .from('developers')
          .select()
          .order('name', ascending: true);

      return (response as List)
          .map((json) => DeveloperModel.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('Error fetching developers: $e');
      rethrow;
    }
  }

  /// Fetch developers by category
  Future<List<DeveloperModel>> fetchDevelopersByCategory(
    String category,
  ) async {
    try {
      final client = _supabaseService.client;

      final response = await client
          .from('developers')
          .select()
          .contains('skills', [category])
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => DeveloperModel.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('Error fetching developers by category: $e');
      rethrow;
    }
  }

  /// Fetch developer by ID
  Future<DeveloperModel> fetchDeveloperById(String id) async {
    try {
      final client = _supabaseService.client;

      final response = await client
          .from('developers')
          .select()
          .eq('id', id)
          .single();

      return DeveloperModel.fromJson(response);
    } catch (e) {
      debugPrint('Error fetching developer: $e');
      rethrow;
    }
  }

  /// Create new developer (admin only)
  Future<DeveloperModel> createDeveloper(Map<String, dynamic> data) async {
    try {
      final client = _supabaseService.client;

      final response = await client
          .from('developers')
          .insert(data)
          .select()
          .single();

      return DeveloperModel.fromJson(response);
    } catch (e) {
      debugPrint('Error creating developer: $e');
      rethrow;
    }
  }

  /// Update developer (admin only)
  Future<DeveloperModel> updateDeveloper(
    String id,
    Map<String, dynamic> updates,
  ) async {
    try {
      final client = _supabaseService.client;

      final response = await client
          .from('developers')
          .update(updates)
          .eq('id', id)
          .select()
          .single();

      return DeveloperModel.fromJson(response);
    } catch (e) {
      debugPrint('Error updating developer: $e');
      rethrow;
    }
  }

  /// Delete developer (admin only)
  Future<void> deleteDeveloper(String id) async {
    try {
      final client = _supabaseService.client;

      await client.from('developers').delete().eq('id', id);
    } catch (e) {
      debugPrint('Error deleting developer: $e');
      rethrow;
    }
  }

  /// Search developers by name or title
  Future<List<DeveloperModel>> searchDevelopers(String query) async {
    try {
      final client = _supabaseService.client;

      final response = await client
          .from('developers')
          .select()
          .or('name.ilike.%$query%,title.ilike.%$query%')
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => DeveloperModel.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('Error searching developers: $e');
      rethrow;
    }
  }
}
