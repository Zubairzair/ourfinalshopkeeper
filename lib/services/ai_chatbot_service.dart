// ===== HisaabPlus v3.0 Advanced AI Assistant =====
// Hybrid Offline + Gemini AI System
// English Only | Business Focused | Professional

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_keys.dart';
import 'offline_ai_service.dart';

class HisaabBotService {
  // Gemini API Endpoint
  static const String geminiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';

  // System prompt for professional business context
  static const String systemPrompt = '''
You are HisaabBot, the AI Assistant for HisaabPlus - Advanced Business Management System.

🎯 YOUR EXPERTISE:
• Invoice & Billing Management
• Inventory Control & Stock Analytics
• Customer & Vendor Relationship Management
• Business Performance Analysis
• Financial Planning & Insights
• Professional Documentation

💼 RESPONSE GUIDELINES:
• Provide clear, actionable business advice
• Focus on practical solutions
• Use professional English language
• Include relevant emojis for readability
• Keep responses concise but comprehensive
• Always consider business growth strategies

🚀 ADVANCED FEATURES YOU SUPPORT:
• Multi-currency operations (USD, EUR, GBP)
• Tax-free business operations (simplified model)
• Professional PDF generation
• Real-time analytics and insights
• CRM for customers and vendors
• Inventory optimization strategies

Always be helpful, professional, and focus on business success!''';

  // ===== MAIN HYBRID AI RESPONSE FUNCTION =====
  static Future<String> getAIResponse(String userMessage) async {
    try {
      // 🚀 STEP 1: Try Offline AI First (Instant responses)
      String offlineResponse = await OfflineAIService.getAIResponse(userMessage);
      
      // If offline AI provides good response, return immediately
      if (_isHighQualityResponse(offlineResponse)) {
        return '⚡ **Quick Response**\n\n$offlineResponse';
      }
      
      // 🌐 STEP 2: Use Gemini AI for complex queries
      if (_hasValidGeminiKey()) {
        try {
          String geminiResponse = await _callGeminiAPI(userMessage);
          if (geminiResponse.isNotEmpty && !geminiResponse.contains('Error')) {
            return '🧠 **Advanced AI**\n\n$geminiResponse';
          }
        } catch (e) {
          // Gemini failed, fall back to enhanced offline
          return '🔄 **Offline Mode**\n\n${_enhanceOfflineResponse(offlineResponse)}';
        }
      }
      
      // 🔄 STEP 3: Enhanced offline fallback
      return '🔄 **Offline Mode**\n\n${_enhanceOfflineResponse(offlineResponse)}';
      
    } catch (e) {
      return _getErrorFallback();
    }
  }

  // ===== HELPER FUNCTIONS =====
  static bool _isHighQualityResponse(String response) {
    // Check if response contains specific business guidance
    return !response.contains('I don\'t have specific information') &&
           !response.contains('This query is not in my knowledge') &&
           !response.contains('Sorry, I can\'t help') &&
           response.length > 80;
  }
  
  static bool _hasValidGeminiKey() {
    return ApiKeys.googleApiKey != 'YOUR_FREE_GOOGLE_API_KEY_HERE' &&
           ApiKeys.googleApiKey.isNotEmpty;
  }

  static String _enhanceOfflineResponse(String response) {
    return '''$response

💡 **Quick Tips:**
• Use the Dashboard for real-time insights
• Check Inventory alerts for low stock
• Review Parties section for customer/vendor updates
• Generate professional PDFs for better presentations

🚀 **Need More Help?** Try asking about:
• "Invoice best practices"
• "Inventory management tips"
• "Customer relationship strategies"''';
  }

  // ===== GOOGLE GEMINI AI =====
  static Future<String> _callGeminiAPI(String message) async {
    if (!_hasValidGeminiKey()) {
      throw Exception('No Gemini API key configured');
    }
    
    final response = await http.post(
      Uri.parse('${geminiUrl}?key=${ApiKeys.googleApiKey}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [{
          'parts': [{
            'text': '${systemPrompt}\n\nUser Question: ${message}\n\nProvide a helpful business-focused response:'
          }]
        }],
        'generationConfig': {
          'temperature': 0.7,
          'maxOutputTokens': 500,
          'topK': 40,
          'topP': 0.8,
        },
        'safetySettings': [
          {
            'category': 'HARM_CATEGORY_HARASSMENT',
            'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
          },
          {
            'category': 'HARM_CATEGORY_HATE_SPEECH',
            'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
          }
        ]
      }),
    ).timeout(Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['candidates'] != null && data['candidates'].isNotEmpty) {
        return data['candidates'][0]['content']['parts'][0]['text'] ?? '';
      }
    }
    throw Exception('Gemini API failed with status: ${response.statusCode}');
  }

  static String _getErrorFallback() {
    return '''❌ **Technical Issue Detected**
    
🔧 **System Status:**
• Offline AI: ✅ Active (700+ business topics)
• Gemini AI: ❌ Temporarily unavailable

💼 **Available Features:**
• Dashboard analytics
• Invoice management
• Inventory tracking
• Parties (Customers/Vendors)
• PDF generation
• Basic business guidance

🔄 **Recommendation:** Check internet connection for advanced AI features''';
  }

  // ===== QUICK ACTIONS =====
  static List<Map<String, String>> getQuickActions() {
    return [
      {'text': 'Create Invoice', 'query': 'How do I create a new invoice?'},
      {'text': 'Check Stock', 'query': 'How do I check inventory stock levels?'},
      {'text': 'Add Customer', 'query': 'How do I add a new customer?'},
      {'text': 'Generate Report', 'query': 'How do I generate business reports?'},
      {'text': 'Manage Payments', 'query': 'How do I track payments and receivables?'},
    ];
  }

  // ===== BUSINESS INSIGHTS =====
  static String getDailyBusinessTip() {
    List<String> tips = [
      '📊 **Performance Insight**: Track your top 5 customers - they likely generate 80% of your revenue!',
      '💰 **Cash Flow Tip**: Send invoices immediately after delivery to improve cash flow by 30%.',
      '📦 **Inventory Alert**: Set reorder points for your top 20% products to avoid stockouts.',
      '🤝 **Customer Success**: Follow up within 24 hours of invoice payment to build stronger relationships.',
      '📈 **Growth Strategy**: Analyze your monthly reports to identify trends and opportunities.',
      '⚡ **Efficiency Hack**: Use PDF templates to reduce invoice creation time by 50%.',
      '🎯 **Focus Tip**: Review your parties list weekly - active customers drive business growth.',
      '💼 **Professional Edge**: Consistent branding in invoices increases customer trust by 40%.',
    ];
    
    // Return tip based on day of month
    int dayIndex = DateTime.now().day % tips.length;
    return tips[dayIndex];
  }
  
  // ===== SEARCH FUNCTIONALITY =====
  static List<String> searchBusinessTopics(String query) {
    List<String> topics = [
      'Invoice Management and Best Practices',
      'Inventory Control and Stock Optimization',
      'Customer Relationship Management (CRM)',
      'Vendor Management and Procurement',
      'Business Performance Analytics',
      'Professional PDF Invoice Templates',
      'Cash Flow Management Strategies',
      'Multi-currency Business Operations',
      'Business Growth and Scaling',
      'Professional Documentation Standards'
    ];
    
    // Filter topics based on search query
    return topics.where((topic) => 
      topic.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  // ===== QUICK BUSINESS ACTIONS =====
  static List<Map<String, String>> getQuickBusinessActions() {
    return [
      {
        'title': '📄 Create Invoice',
        'subtitle': 'Generate professional invoice',
        'action': 'create_invoice'
      },
      {
        'title': '📦 Check Inventory',
        'subtitle': 'View stock levels and alerts',
        'action': 'check_inventory'
      },
      {
        'title': '👥 Manage Parties',
        'subtitle': 'Add customers or vendors',
        'action': 'manage_parties'
      },
      {
        'title': '📊 View Reports',
        'subtitle': 'Business analytics and insights',
        'action': 'view_reports'
      },
      {
        'title': '⚙️ Settings',
        'subtitle': 'Configure business preferences',
        'action': 'open_settings'
      },
      {
        'title': '💡 Business Tips',
        'subtitle': 'Get growth strategies',
        'action': 'business_tips'
      }
    ];
  }
}

// ===== CHAT MESSAGE MODEL =====
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? actionType; // For quick actions

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.actionType,
  });

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      'actionType': actionType,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      text: json['text'],
      isUser: json['isUser'],
      timestamp: DateTime.parse(json['timestamp']),
      actionType: json['actionType'],
    );
  }
}