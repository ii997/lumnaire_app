import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lumnaire_app/models/hiring_request_model.dart';
import 'package:lumnaire_app/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service for database operations on hiring_requests table
class HiringDatabaseService {
  final SupabaseService _supabaseService;

  HiringDatabaseService(this._supabaseService);

  /// Create a new hiring request
  ///
  /// Throws:
  /// - [PostgrestException] for database errors (RLS, constraints, etc.)
  /// - [SocketException] for network connectivity issues
  /// - [TimeoutException] for request timeouts
  /// - [FormatException] for data parsing errors
  Future<HiringRequestModel> createHiringRequest(
    HiringRequestModel request,
  ) async {
    try {
      final client = _supabaseService.client;

      debugPrint(
        '📤 Creating hiring request for developer: ${request.developerId}',
      );

      final response = await client
          .from('hiring_requests')
          .insert(request.toInsertJson())
          .select()
          .single()
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw TimeoutException('Request timed out'),
          );

      debugPrint('✅ Hiring request created successfully: ${response['id']}');
      return HiringRequestModel.fromJson(response);
    } on PostgrestException catch (e) {
      debugPrint('❌ Database error creating hiring request: ${e.message}');
      // Handle specific database errors
      if (e.code == '23505') {
        throw Exception(
          'You already have a pending request for this developer',
        );
      } else if (e.code == '42501') {
        throw Exception('Permission denied. Please sign in again.');
      } else if (e.code == '23503') {
        throw Exception('Invalid client or developer ID');
      } else {
        throw Exception('Database error: ${e.message}');
      }
    } on SocketException catch (e) {
      debugPrint('❌ Network error: $e');
      throw Exception('No internet connection. Please check your network.');
    } on TimeoutException catch (e) {
      debugPrint('❌ Timeout error: $e');
      throw Exception('Request timed out. Please try again.');
    } on FormatException catch (e) {
      debugPrint('❌ Format error: $e');
      throw Exception('Invalid data format. Please contact support.');
    } catch (e) {
      debugPrint('❌ Unexpected error creating hiring request: $e');
      throw Exception('Something went wrong. Please try again later.');
    }
  }

  /// Get all hiring requests for the current client
  ///
  /// Returns list of hiring requests ordered by creation date (newest first)
  Future<List<HiringRequestModel>> getClientRequests() async {
    try {
      final client = _supabaseService.client;

      debugPrint('📥 Fetching hiring requests for current client');

      final response = await client
          .from('hiring_requests')
          .select()
          .order('created_at', ascending: false)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw TimeoutException('Request timed out'),
          );

      debugPrint('✅ Fetched ${(response as List).length} hiring requests');

      return (response as List)
          .map((json) => HiringRequestModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      debugPrint('❌ Database error fetching requests: ${e.message}');
      if (e.code == '42501') {
        throw Exception('Permission denied. Please sign in again.');
      }
      throw Exception('Failed to load hiring requests: ${e.message}');
    } on SocketException catch (e) {
      debugPrint('❌ Network error: $e');
      throw Exception('No internet connection. Please check your network.');
    } on TimeoutException catch (e) {
      debugPrint('❌ Timeout error: $e');
      throw Exception('Request timed out. Please try again.');
    } catch (e) {
      debugPrint('❌ Unexpected error fetching requests: $e');
      throw Exception('Failed to load hiring requests.');
    }
  }

  /// Get a single hiring request by ID
  Future<HiringRequestModel> getRequestById(String requestId) async {
    try {
      final client = _supabaseService.client;

      debugPrint('📥 Fetching hiring request: $requestId');

      final response = await client
          .from('hiring_requests')
          .select()
          .eq('id', requestId)
          .single()
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw TimeoutException('Request timed out'),
          );

      debugPrint('✅ Fetched hiring request: $requestId');
      return HiringRequestModel.fromJson(response);
    } on PostgrestException catch (e) {
      debugPrint('❌ Database error fetching request: ${e.message}');
      if (e.code == 'PGRST116') {
        throw Exception('Hiring request not found');
      } else if (e.code == '42501') {
        throw Exception('Permission denied. Please sign in again.');
      }
      throw Exception('Failed to load hiring request: ${e.message}');
    } on SocketException catch (e) {
      debugPrint('❌ Network error: $e');
      throw Exception('No internet connection. Please check your network.');
    } on TimeoutException catch (e) {
      debugPrint('❌ Timeout error: $e');
      throw Exception('Request timed out. Please try again.');
    } catch (e) {
      debugPrint('❌ Unexpected error fetching request: $e');
      throw Exception('Failed to load hiring request.');
    }
  }

  /// Update the status of a hiring request
  ///
  /// Valid statuses: pending, accepted, rejected, in_progress, completed, cancelled
  Future<HiringRequestModel> updateRequestStatus(
    String requestId,
    String newStatus,
  ) async {
    try {
      final client = _supabaseService.client;

      debugPrint('📝 Updating request $requestId status to: $newStatus');

      final response = await client
          .from('hiring_requests')
          .update({'status': newStatus})
          .eq('id', requestId)
          .select()
          .single()
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw TimeoutException('Request timed out'),
          );

      debugPrint('✅ Request status updated successfully');
      return HiringRequestModel.fromJson(response);
    } on PostgrestException catch (e) {
      debugPrint('❌ Database error updating status: ${e.message}');
      if (e.code == 'PGRST116') {
        throw Exception('Hiring request not found');
      } else if (e.code == '42501') {
        throw Exception(
          'Permission denied. You can only update your own requests.',
        );
      } else if (e.code == '23514') {
        throw Exception('Invalid status value');
      }
      throw Exception('Failed to update status: ${e.message}');
    } on SocketException catch (e) {
      debugPrint('❌ Network error: $e');
      throw Exception('No internet connection. Please check your network.');
    } on TimeoutException catch (e) {
      debugPrint('❌ Timeout error: $e');
      throw Exception('Request timed out. Please try again.');
    } catch (e) {
      debugPrint('❌ Unexpected error updating status: $e');
      throw Exception('Failed to update request status.');
    }
  }

  /// Delete a hiring request
  Future<void> deleteRequest(String requestId) async {
    try {
      final client = _supabaseService.client;

      debugPrint('🗑️ Deleting hiring request: $requestId');

      await client
          .from('hiring_requests')
          .delete()
          .eq('id', requestId)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw TimeoutException('Request timed out'),
          );

      debugPrint('✅ Hiring request deleted successfully');
    } on PostgrestException catch (e) {
      debugPrint('❌ Database error deleting request: ${e.message}');
      if (e.code == '42501') {
        throw Exception(
          'Permission denied. You can only delete your own requests.',
        );
      }
      throw Exception('Failed to delete request: ${e.message}');
    } on SocketException catch (e) {
      debugPrint('❌ Network error: $e');
      throw Exception('No internet connection. Please check your network.');
    } on TimeoutException catch (e) {
      debugPrint('❌ Timeout error: $e');
      throw Exception('Request timed out. Please try again.');
    } catch (e) {
      debugPrint('❌ Unexpected error deleting request: $e');
      throw Exception('Failed to delete request.');
    }
  }

  /// Check if client has a pending request for a specific developer
  Future<bool> hasPendingRequest(String developerId) async {
    try {
      final client = _supabaseService.client;

      final response = await client
          .from('hiring_requests')
          .select('id')
          .eq('developer_id', developerId)
          .eq('status', 'pending')
          .maybeSingle()
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw TimeoutException('Request timed out'),
          );

      return response != null;
    } catch (e) {
      debugPrint('❌ Error checking pending request: $e');
      // Return false on error to allow user to proceed
      return false;
    }
  }
}
