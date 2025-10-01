# 💰 HisaabPlus v1.0 

**Pakistani Rupee Focused Business Management | Modern UI | Professional Grade**

[![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue.svg)](https://flutter.dev/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Version](https://img.shields.io/badge/Version-3.0.0_PKR-green.svg)](pubspec.yaml)
[![Currency](https://img.shields.io/badge/Currency-PKR_Only-00695C.svg)](#)

---

## 📋 **Overview**

HisaabPlus v1.0 PKR Edition is a **specialized business management system** designed specifically for Pakistani businesses. Built with Flutter and optimized for Pakistani Rupee (PKR) currency, it provides comprehensive tools for managing invoices, inventory, customers, vendors, and business analytics with Pakistani business practices in mind.

### 🎯 **Key Highlights**
- 🇵🇰 **Pakistan-Focused**: Designed specifically for Pakistani businesses
- 💰 **PKR Only**: Optimized Pakistani Rupee currency system
- 🧠 **AI-Powered**: Google Gemini AI assistant for business guidance  
- 👥 **Advanced CRM**: Unified customer and vendor management system
- 📄 **Professional PDFs**: Modern, customizable invoice templates
- 🚫 **Tax-Free Operations**: Simplified business model without tax calculations
- 📱 **Modern UI**: Material Design 3 with Pakistan-inspired aesthetics

---

## ✨ **Core Features**

### 🏢 **Business Management**
- **Enhanced Dashboard**: Real-time business metrics with PKR formatting
- **Advanced Invoice System**: Professional invoice creation with PKR optimization
- **Inventory Control**: Advanced product and stock management
- **Parties Management**: Unified CRM for customers and vendors
- **PKR Analytics**: Comprehensive business reports in Pakistani Rupees

### 💰 **PKR Currency Features**
- **Pakistani Number Formatting**: 1,00,000 style formatting
- **Rupee Symbol**: Native ₨ symbol support
- **Decimal Control**: Configurable decimal places
- **Compact Display**: Lac/Crore notation for large amounts
- **Invoice Optimization**: PKR-specific invoice layouts

### 🤖 **AI Assistant**
- **Gemini Integration**: Google's advanced AI for business guidance
- **Pakistan Context**: Business advice tailored for Pakistani market
- **Smart Fallback**: Hybrid online/offline system

### 📊 **Advanced Features**
- **Professional PDFs**: PKR-optimized invoice and report templates  
- **CRM System**: Complete customer relationship management
- **Vendor Management**: Supplier relationship tracking
- **Real-time Analytics**: Business performance monitoring in PKR
- **Modern UI**: Pakistan-inspired color scheme and design

---

## 💰 **PKR Currency System**

### **Currency Formatting**
```dart
// Examples of PKR formatting
125000.50 → Rs. 1,25,000  (with separators)
125000.50 → Rs. 1.25 Lac   (compact format)
125000.50 → ₨ 125,000.50   (with decimals)
```

### **Features**
- **Symbol Options**: Rs. or ₨ symbols
- **Thousand Separators**: Pakistani style (1,00,000)
- **Decimal Control**: 0, 1, or 2 decimal places
- **Compact Format**: Automatic Lac/Crore conversion
- **Context-Aware**: Different formats for different screens

### **Business Contexts**
- **Invoice Display**: Full formatting with symbol
- **Dashboard Cards**: Compact Lac/Crore format
- **Reports**: Detailed formatting with separators
- **Input Fields**: Clean number entry

---

## 🛠️ **Technology Stack**

| Component | Technology |
|-----------|------------|
| **Framework** | Flutter 3.0+ |
| **Language** | Dart |
| **Database** | SQLite |
| **State Management** | Provider |
| **AI Integration** | Google Gemini |
| **PDF Generation** | PDF & Printing packages |
| **Currency Formatting** | Custom PKR Formatter |
| **Architecture** | Clean Architecture |

---

## 🚀 **Quick Start**

### **Prerequisites**
- Flutter SDK (3.0 or higher)
- Dart SDK
- Android Studio or VS Code
- Android/iOS device or emulator

### **Installation**

1. **Clone the repository**
   ```bash
   git clone https://github.com/MavCodeAI/HP6.git
   cd HP6
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

### **Optional: AI Configuration**

To enable Gemini AI features:

1. Get a free API key from [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Open `lib/config/api_keys.dart`
3. Replace `YOUR_FREE_GOOGLE_API_KEY_HERE` with your actual API key
4. Rebuild the app: `flutter run`

---

## 📱 **Screenshots**

### Enhanced Dashboard (PKR Edition)
![PKR Dashboard](screenshots/pkr_dashboard.png)

### Advanced Settings (PKR Focused)
![PKR Settings](screenshots/pkr_settings.png)

### Professional Invoice (PKR Optimized)
![PKR Invoice](screenshots/pkr_invoice.png)

---

## 💼 **Business Features**

### **PKR-Optimized Parties Management**
- **Customers**: Complete CRM with PKR credit limits and payment terms
- **Vendors**: Supplier management with PKR transaction tracking
- **Advanced Search**: Filter by balance ranges in PKR
- **Transaction History**: Complete PKR payment tracking
- **Pakistani Context**: Business practices suited for Pakistani market

### **Advanced Invoice System**
- **PKR Templates**: Professional designs optimized for Pakistani businesses
- **Pakistani Formatting**: Native number formatting (1,00,000 style)
- **No Tax Calculations**: Clean, simplified billing
- **PDF Generation**: High-quality, PKR-formatted invoices
- **Status Tracking**: Draft, Sent, Paid, Overdue management

### **Inventory Management**
- **Product Catalog**: Comprehensive product information in PKR
- **Stock Tracking**: Real-time inventory monitoring with PKR values
- **Supplier Integration**: Link products to vendor parties
- **Low Stock Alerts**: PKR-based reorder notifications
- **Pakistani Units**: Common measurement units used in Pakistan

---

## 🎨 **PKR Edition Design System**

### **Pakistan-Inspired Color Palette**
- **Primary**: #00695C (Dark Teal - Pakistan Green inspired)
- **Secondary**: #4CAF50 (Success Green)
- **Accent**: #E8F5E8 (Light Green)
- **Error**: #F44336 (Error Red)
- **Surface**: #FAFAFA (Light Surface)

### **Typography**
- **Display**: Bold headers with PKR emphasis
- **Headline**: Section titles optimized for PKR content
- **Body**: Regular content with PKR formatting
- **Currency**: Special formatting for PKR amounts

---

## 📊 **PKR Database Schema**

### **Core Tables**
- `parties`: Customer and vendor management with PKR fields
- `party_transactions`: PKR payment and interaction history
- `invoices`: Professional invoice system with PKR optimization
- `invoice_items`: Detailed line items in PKR
- `products`: Inventory management with PKR pricing
- `stock_movements`: PKR inventory tracking
- `business_settings`: PKR-specific company configuration

---

## 🔧 **PKR Configuration**

### **Business Settings**
- Company information with Pakistani details
- Invoice prefixes and numbering
- PKR formatting preferences
- Pakistani business templates
- NTN/STRN tax number support (optional)

### **PKR Settings**
- Currency symbol preferences (Rs. or ₨)
- Thousand separator settings
- Decimal place configuration
- Compact format thresholds
- Pakistani number formatting

---

## 📈 **Performance**

### **PKR Optimizations**
- **Fast Formatting**: Optimized PKR number conversion
- **Memory Efficient**: Smart caching of formatted amounts
- **Database Indexing**: Fast PKR-based queries
- **UI Responsiveness**: Smooth PKR amount updates

### **Benchmarks**
- **PKR Formatting**: < 1ms per amount
- **Invoice Generation**: < 1 second
- **PKR Report Loading**: < 2 seconds
- **PDF Creation**: < 5 seconds

---

## 🧪 **Testing**

```bash
# Run unit tests including PKR formatter tests
flutter test

# Run PKR-specific integration tests
flutter test integration_test/pkr_tests/

# Test PKR formatting performance
flutter test test/currency_formatter_test.dart
```

---

## 💰 **PKR Usage Examples**

### **Basic Usage**
```dart
import 'package:hisaabplus/utils/currency_formatter.dart';

// Initialize PKR formatter
PKRFormatter.initialize(
  showSymbol: true,
  useThousandSeparator: true,
  decimalPlaces: 0,
);

// Format amounts
double amount = 125000.50;
String formatted = amount.toPKR();  // Rs. 1,25,000
String compact = amount.toPKRCompact();  // Rs. 1.25 Lac
```

### **Extension Methods**
```dart
// Use extension methods for easy formatting
125000.0.toPKR()         // Rs. 1,25,000
125000.0.toPKRCompact()  // Rs. 1.25 Lac
125000.0.toPKRInvoice()  // Rs. 1,25,000 (invoice format)
```

---

## 📦 **Build & Release**

### **Android APK**
```bash
flutter build apk --release --flavor=pkr
```

### **iOS IPA**
```bash
flutter build ios --release --flavor=pkr
```

---

## 🤝 **Contributing**

We welcome contributions! Please see our [Contributing Guide](CONTRIBUTING.md) for details.

### **PKR-Specific Contributions**
- Currency formatting improvements
- Pakistani business context features
- UI/UX enhancements for Pakistani users
- Documentation in Urdu (optional)

---

## 📄 **License**

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 📞 **Support**

### **Contact**
- **Email**: support.pkr@hisaabplus.com
- **GitHub Issues**: [Report a Bug](https://github.com/MavCodeAI/HP6/issues)
- **Pakistani Users**: Special support for Pakistani businesses

---

## 🎯 **PKR Edition Roadmap**

### **Upcoming Features**
- [ ] Bank integration with Pakistani banks
- [ ] Mobile payment support (JazzCash, EasyPaisa)
- [ ] Urdu language support (optional)
- [ ] Pakistani business templates
- [ ] GST/Sales tax support (optional)
- [ ] Multi-branch support

---

## 🏆 **Acknowledgments**

- Flutter team for the amazing framework
- Google for Gemini AI integration
- Pakistani business community for feedback
- Material Design team for design guidelines

---

## 📊 **Project Stats**

![GitHub stars](https://img.shields.io/github/stars/MavCodeAI/HP6?style=social)
![GitHub forks](https://img.shields.io/github/forks/MavCodeAI/HP6?style=social)
![PKR Users](https://img.shields.io/badge/PKR_Users-Growing-00695C.svg)

---

<div align="center">
  <h3>💰 HisaabPlus v3.0 PKR Edition</h3>
  <p><strong>Pakistani Business Management System</strong></p>
  <p>Built with ❤️ for Pakistani Businesses | Powered by Google Gemini AI</p>
  
  <a href="#top">⬆️ Back to Top</a>
</div>