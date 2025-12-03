// lib/features/wake_words/data/models/sos_recipient_model.dart

import 'dart:convert';

/// Represents a single recipient in an SOS alert with their individual message
class SosRecipientModel {
  final String id;
  final String name;
  final String phone;
  final String contactType;
  final String message; // Individual message for this recipient

  const SosRecipientModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.contactType,
    required this.message,
  });

  factory SosRecipientModel.fromJson(Map<String, dynamic> json) {
    return SosRecipientModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown',
      phone: json['phone'] as String? ?? '',
      contactType: json['contactType'] as String? ?? 'sms',
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'contactType': contactType,
    'message': message,
  };

  /// Parse a list of recipients from the sent_to JSON string
  static List<SosRecipientModel> parseRecipientsList(String? sentToJson) {
    if (sentToJson == null || sentToJson.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(sentToJson);

      if (decoded is List) {
        return decoded
            .map((item) {
              if (item is Map<String, dynamic>) {
                return SosRecipientModel.fromJson(item);
              }
              return null;
            })
            .whereType<SosRecipientModel>()
            .toList();
      }
    } catch (e) {
      print('❌ Error parsing recipients: $e');
    }

    return [];
  }

  /// Convert list of recipients to JSON string for storage
  static String recipientsToJson(List<SosRecipientModel> recipients) {
    return jsonEncode(recipients.map((r) => r.toJson()).toList());
  }
}
