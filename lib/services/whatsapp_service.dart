// WhatsApp integration service - invoice sharing اور communication

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/audit_service.dart';
import '../utils/currency_formatter.dart';
import '../models/enums.dart';

class WhatsAppService {
  static final WhatsAppService _instance = WhatsAppService._internal();
  factory WhatsAppService() => _instance;
  WhatsAppService._internal();

  bool _isInitialized = false;
  
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    _isInitialized = true;
    debugPrint('WhatsApp service initialized');
  }

  // Check if WhatsApp is installed
  Future<bool> isWhatsAppInstalled() async {
    try {
      const whatsappUrl = 'whatsapp://send?text=test';
      return await canLaunchUrl(Uri.parse(whatsappUrl));
    } catch (e) {
      debugPrint('Error checking WhatsApp installation: $e');
      return false;
    }
  }

  // Send invoice via WhatsApp
  Future<bool> sendInvoiceViaWhatsApp({
    required String phoneNumber,
    required String invoiceNumber,
    required String customerName,
    required double totalAmount,
    required List<Map<String, dynamic>> items,
    String? additionalMessage,
    String? pdfPath,
  }) async {
    try {
      if (!await isWhatsAppInstalled()) {
        debugPrint('WhatsApp is not installed');
        return false;
      }

      final message = _generateInvoiceMessage(
        invoiceNumber: invoiceNumber,
        customerName: customerName,
        totalAmount: totalAmount,
        items: items,
        additionalMessage: additionalMessage,
      );

      final success = await _sendWhatsAppMessage(
        phoneNumber: phoneNumber,
        message: message,
        filePath: pdfPath,
      );

      if (success) {
        await AuditService().logAction(
          action: 'send_invoice_whatsapp',
          entity: 'invoice',
          entityId: invoiceNumber,
          newData: {
            'phoneNumber': phoneNumber,
            'customerName': customerName,
            'totalAmount': totalAmount,
            'timestamp': DateTime.now().toIso8601String(),
          },
        );
      }

      return success;
    } catch (e) {
      debugPrint('Error sending invoice via WhatsApp: $e');
      return false;
    }
  }

  // Send payment reminder via WhatsApp
  Future<bool> sendPaymentReminderViaWhatsApp({
    required String phoneNumber,
    required String customerName,
    required double amount,
    required DateTime dueDate,
    required String invoiceNumber,
    String? customMessage,
  }) async {
    try {
      if (!await isWhatsAppInstalled()) {
        debugPrint('WhatsApp is not installed');
        return false;
      }

      final message = _generatePaymentReminderMessage(
        customerName: customerName,
        amount: amount,
        dueDate: dueDate,
        invoiceNumber: invoiceNumber,
        customMessage: customMessage,
      );

      final success = await _sendWhatsAppMessage(
        phoneNumber: phoneNumber,
        message: message,
      );

      if (success) {
        await AuditService().logAction(
          action: 'send_payment_reminder_whatsapp',
          entity: 'payment_reminder',
          entityId: invoiceNumber,
          newData: {
            'phoneNumber': phoneNumber,
            'customerName': customerName,
            'amount': amount,
            'dueDate': dueDate.toIso8601String(),
            'timestamp': DateTime.now().toIso8601String(),
          },
        );
      }

      return success;
    } catch (e) {
      debugPrint('Error sending payment reminder via WhatsApp: $e');
      return false;
    }
  }

  // Send quotation via WhatsApp
  Future<bool> sendQuotationViaWhatsApp({
    required String phoneNumber,
    required String quotationNumber,
    required String customerName,
    required double totalAmount,
    required List<Map<String, dynamic>> items,
    required DateTime validUntil,
    String? additionalMessage,
    String? pdfPath,
  }) async {
    try {
      if (!await isWhatsAppInstalled()) {
        debugPrint('WhatsApp is not installed');
        return false;
      }

      final message = _generateQuotationMessage(
        quotationNumber: quotationNumber,
        customerName: customerName,
        totalAmount: totalAmount,
        items: items,
        validUntil: validUntil,
        additionalMessage: additionalMessage,
      );

      final success = await _sendWhatsAppMessage(
        phoneNumber: phoneNumber,
        message: message,
        filePath: pdfPath,
      );

      if (success) {
        await AuditService().logAction(
          action: 'send_quotation_whatsapp',
          entity: 'quotation',
          entityId: quotationNumber,
          newData: {
            'phoneNumber': phoneNumber,
            'customerName': customerName,
            'totalAmount': totalAmount,
            'validUntil': validUntil.toIso8601String(),
            'timestamp': DateTime.now().toIso8601String(),
          },
        );
      }

      return success;
    } catch (e) {
      debugPrint('Error sending quotation via WhatsApp: $e');
      return false;
    }
  }

  // Send custom business message
  Future<bool> sendCustomMessage({
    required String phoneNumber,
    required String message,
    String? filePath,
  }) async {
    try {
      if (!await isWhatsAppInstalled()) {
        debugPrint('WhatsApp is not installed');
        return false;
      }

      final success = await _sendWhatsAppMessage(
        phoneNumber: phoneNumber,
        message: message,
        filePath: filePath,
      );

      if (success) {
        await AuditService().logAction(
          action: 'send_custom_message_whatsapp',
          entity: 'message',
          entityId: DateTime.now().millisecondsSinceEpoch.toString(),
          newData: {
            'phoneNumber': phoneNumber,
            'messageLength': message.length,
            'timestamp': DateTime.now().toIso8601String(),
          },
        );
      }

      return success;
    } catch (e) {
      debugPrint('Error sending custom message via WhatsApp: $e');
      return false;
    }
  }

  // Send business status update
  Future<bool> sendBusinessUpdate({
    required List<String> phoneNumbers,
    required String updateMessage,
    String? imageOrPdfPath,
  }) async {
    try {
      if (!await isWhatsAppInstalled()) {
        debugPrint('WhatsApp is not installed');
        return false;
      }

      bool allSent = true;
      for (final phoneNumber in phoneNumbers) {
        final success = await _sendWhatsAppMessage(
          phoneNumber: phoneNumber,
          message: updateMessage,
          filePath: imageOrPdfPath,
        );
        
        if (!success) {
          allSent = false;
        }
        
        // Add delay between messages to avoid spam
        await Future.delayed(const Duration(milliseconds: 500));
      }

      await AuditService().logAction(
        action: 'send_business_update_whatsapp',
        entity: 'broadcast_message',
        entityId: DateTime.now().millisecondsSinceEpoch.toString(),
        newData: {
          'recipientCount': phoneNumbers.length,
          'successfulSends': allSent ? phoneNumbers.length : 'partial',
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      return allSent;
    } catch (e) {
      debugPrint('Error sending business update via WhatsApp: $e');
      return false;
    }
  }

  // Private method to send WhatsApp message
  Future<bool> _sendWhatsAppMessage({
    required String phoneNumber,
    required String message,
    String? filePath,
  }) async {
    try {
      // Clean phone number (remove spaces, dashes, etc.)
      final cleanPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      
      if (filePath != null && await File(filePath).exists()) {
        // Send with attachment using share
        final XFile file = XFile(filePath);
        await Share.shareXFiles(
          [file],
          text: message,
        );
        return true;
      } else {
        // Send text message only
        final encodedMessage = Uri.encodeComponent(message);
        final whatsappUrl = 'whatsapp://send?phone=$cleanPhoneNumber&text=$encodedMessage';
        
        if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
          await launchUrl(Uri.parse(whatsappUrl));
          return true;
        }
      }
      
      return false;
    } catch (e) {
      debugPrint('Error in _sendWhatsAppMessage: $e');
      return false;
    }
  }

  // Generate invoice message template
  String _generateInvoiceMessage({
    required String invoiceNumber,
    required String customerName,
    required double totalAmount,
    required List<Map<String, dynamic>> items,
    String? additionalMessage,
  }) {
    final StringBuffer message = StringBuffer();
    
    // Header
    message.writeln('📄 *INVOICE*');
    message.writeln('');
    message.writeln('Dear $customerName,');
    message.writeln('');
    message.writeln('Invoice Number: *#$invoiceNumber*');
    message.writeln('Date: ${DateTime.now().toString().split(' ')[0]}');
    message.writeln('');
    
    // Items
    message.writeln('*Items:*');
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final itemName = (item['name'] ?? 'Item ${i + 1}').toString();
      final num qtyNum = (item['quantity'] ?? 1) as num;
      final double quantity = qtyNum.toDouble();
      final double price = ((item['price'] ?? 0) as num).toDouble();
      final double total = quantity * price;
      
      message.writeln('${i + 1}. $itemName');
      message.writeln('   Qty: ${quantity.toStringAsFixed(quantity % 1 == 0 ? 0 : 2)} × ${price.toPKR()} = ${total.toPKR()}');
      message.writeln('');
    }
    
    // Total
    message.writeln('─────────────────────');
    message.writeln('*Total Amount: ${totalAmount.toStringAsFixed(2)}*');
    message.writeln('─────────────────────');
    message.writeln('');
    
    // Additional message
    if (additionalMessage != null && additionalMessage.isNotEmpty) {
      message.writeln(additionalMessage);
      message.writeln('');
    }
    
    // Footer
    message.writeln('Thank you for your business! 🙏');
    message.writeln('');
    message.writeln('Best regards,');
    message.writeln('HisaabPlus Business Team');
    
    return message.toString();
  }

  // Generate payment reminder message template
  String _generatePaymentReminderMessage({
    required String customerName,
    required double amount,
    required DateTime dueDate,
    required String invoiceNumber,
    String? customMessage,
  }) {
    final StringBuffer message = StringBuffer();
    
    // Header
    message.writeln('🔔 *PAYMENT REMINDER*');
    message.writeln('');
    message.writeln('Dear $customerName,');
    message.writeln('');
    
    // Custom message or default
    if (customMessage != null && customMessage.isNotEmpty) {
      message.writeln(customMessage);
      message.writeln('');
    } else {
      message.writeln('This is a friendly reminder that your payment is due.');
      message.writeln('');
    }
    
    // Payment details
    message.writeln('*Payment Details:*');
    message.writeln('Invoice: #$invoiceNumber');
    message.writeln('Amount: *${amount.toStringAsFixed(2)}*');
    message.writeln('Due Date: ${dueDate.toString().split(' ')[0]}');
    message.writeln('');
    
    // Status
    final now = DateTime.now();
    if (dueDate.isBefore(now)) {
      final overdueDays = now.difference(dueDate).inDays;
      message.writeln('⚠️ This payment is *$overdueDays days overdue*');
    } else {
      final remainingDays = dueDate.difference(now).inDays;
      if (remainingDays <= 3) {
        message.writeln('⏰ Payment due in *$remainingDays days*');
      } else {
        message.writeln('📅 Payment due on ${dueDate.toString().split(' ')[0]}');
      }
    }
    message.writeln('');
    
    // Footer
    message.writeln('Please make the payment at your earliest convenience.');
    message.writeln('');
    message.writeln('For any queries, please contact us.');
    message.writeln('');
    message.writeln('Thank you for your cooperation! 🙏');
    message.writeln('');
    message.writeln('Best regards,');
    message.writeln('HisaabPlus Business Team');
    
    return message.toString();
  }

  // Generate quotation message template
  String _generateQuotationMessage({
    required String quotationNumber,
    required String customerName,
    required double totalAmount,
    required List<Map<String, dynamic>> items,
    required DateTime validUntil,
    String? additionalMessage,
  }) {
    final StringBuffer message = StringBuffer();
    
    // Header
    message.writeln('💼 *QUOTATION*');
    message.writeln('');
    message.writeln('Dear $customerName,');
    message.writeln('');
    message.writeln('Thank you for your inquiry. Please find our quotation below:');
    message.writeln('');
    message.writeln('Quotation Number: *#$quotationNumber*');
    message.writeln('Date: ${DateTime.now().toString().split(' ')[0]}');
    message.writeln('Valid Until: ${validUntil.toString().split(' ')[0]}');
    message.writeln('');
    
    // Items
    message.writeln('*Quoted Items:*');
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final itemName = (item['name'] ?? 'Item ${i + 1}').toString();
      final num qtyNum = (item['quantity'] ?? 1) as num;
      final double quantity = qtyNum.toDouble();
      final double price = ((item['price'] ?? 0) as num).toDouble();
      final double total = quantity * price;
      
      message.writeln('${i + 1}. $itemName');
      message.writeln('   Qty: ${quantity.toStringAsFixed(quantity % 1 == 0 ? 0 : 2)} × ${price.toStringAsFixed(2)} = ${total.toStringAsFixed(2)}');
      message.writeln('');
    }
    
    // Total
    message.writeln('─────────────────────');
    message.writeln('*Total Quoted Amount: ${totalAmount.toStringAsFixed(2)}*');
    message.writeln('─────────────────────');
    message.writeln('');
    
    // Validity notice
    final remainingDays = validUntil.difference(DateTime.now()).inDays;
    if (remainingDays > 0) {
      message.writeln('⏰ This quotation is valid for *$remainingDays more days*');
    } else {
      message.writeln('⚠️ This quotation has expired');
    }
    message.writeln('');
    
    // Additional message
    if (additionalMessage != null && additionalMessage.isNotEmpty) {
      message.writeln(additionalMessage);
      message.writeln('');
    }
    
    // Footer
    message.writeln('Please let us know if you would like to proceed with this order.');
    message.writeln('');
    message.writeln('Thank you for considering our services! 🙏');
    message.writeln('');
    message.writeln('Best regards,');
    message.writeln('HisaabPlus Business Team');
    
    return message.toString();
  }

  // Get WhatsApp message templates
  List<Map<String, String>> getMessageTemplates() {
    return [
      {
        'name': 'Invoice Follow-up',
        'template': 'Dear [CUSTOMER_NAME],\n\nWe hope you received our invoice #[INVOICE_NUMBER] for [AMOUNT]. Please confirm receipt and expected payment date.\n\nThank you!'
      },
      {
        'name': 'Payment Received',
        'template': 'Dear [CUSTOMER_NAME],\n\nWe have received your payment of [AMOUNT] for invoice #[INVOICE_NUMBER]. Thank you for your prompt payment!\n\nBest regards'
      },
      {
        'name': 'New Product Announcement',
        'template': '🎉 Exciting News!\n\nWe have new products available. Check out our latest offerings and special prices.\n\nContact us for more details!'
      },
      {
        'name': 'Seasonal Greetings',
        'template': '''🌟 Season's Greetings!\n\nWishing you and your family a wonderful [OCCASION]. Thank you for being our valued customer.\n\nBest wishes'''
      },
    ];
  }

  // Format phone number for WhatsApp
  String formatPhoneNumberForWhatsApp(String phoneNumber) {
    // Remove all non-digit characters except +
    String cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    
    // If it doesn't start with +, add Pakistan country code
    if (!cleaned.startsWith('+')) {
      if (cleaned.startsWith('92')) {
        cleaned = '+$cleaned';
      } else if (cleaned.startsWith('0')) {
        cleaned = '+92${cleaned.substring(1)}';
      } else {
        cleaned = '+92$cleaned';
      }
    }
    
    return cleaned;
  }

  // Check if phone number is valid for WhatsApp
  bool isValidWhatsAppNumber(String phoneNumber) {
    final formatted = formatPhoneNumberForWhatsApp(phoneNumber);
    // Basic validation: should start with + and have at least 10 digits
    return formatted.length >= 10 && formatted.startsWith('+');
  }

  // Send bulk messages with rate limiting
  Future<Map<String, bool>> sendBulkMessages({
    required List<String> phoneNumbers,
    required String message,
    String? filePath,
    int delayBetweenMessages = 2000, // milliseconds
  }) async {
    final Map<String, bool> results = {};
    
    for (final phoneNumber in phoneNumbers) {
      final success = await _sendWhatsAppMessage(
        phoneNumber: phoneNumber,
        message: message,
        filePath: filePath,
      );
      
      results[phoneNumber] = success;
      
      // Add delay to prevent spam
      if (phoneNumbers.indexOf(phoneNumber) < phoneNumbers.length - 1) {
        await Future.delayed(Duration(milliseconds: delayBetweenMessages));
      }
    }
    
    return results;
  }
}