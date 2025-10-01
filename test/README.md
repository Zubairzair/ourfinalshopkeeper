# Test Documentation for HisaabPlus v3.0 PKR Edition

## Test Structure Overview

This directory contains comprehensive tests for the HisaabPlus application, focusing on PKR currency functionality and business logic.

### Test Categories

#### 1. Unit Tests
- **Currency Formatter Tests** (`currency_formatter_test.dart`)
- **Model Tests** (`models/`)
- **Service Tests** (`services/`)
- **Provider Tests** (`providers/`)
- **Utility Tests** (`utils/`)

#### 2. Integration Tests
- **PKR Integration Tests** (`integration_test/pkr_tests/`)
- **Feature Integration Tests**
- **End-to-End User Flows**

### Key Test Features

#### PKR Currency Testing
- Pakistani number formatting (1,00,000 style)
- Lac/Crore notation for large amounts
- Currency symbol handling (Rs. vs ₨)
- Decimal place configuration
- Performance testing for formatting

#### Business Logic Testing
- Invoice creation and management
- Inventory tracking and alerts
- Customer/vendor management
- Financial calculations
- Report generation

#### UI/UX Testing
- Screen navigation
- Data input validation
- User interaction flows
- Responsive design
- Accessibility features

## Running Tests

### Unit Tests
```bash
# Run all unit tests
flutter test

# Run specific test file
flutter test test/currency_formatter_test.dart

# Run tests with coverage
flutter test --coverage
```

### Integration Tests
```bash
# Run PKR integration tests
flutter test integration_test/pkr_tests/

# Run all integration tests
flutter test integration_test/
```

### Performance Tests
```bash
# Test PKR formatting performance
flutter test test/currency_formatter_test.dart --plain-name="Test performance"
```

## Test Configuration

### Test Dependencies
Required in `pubspec.yaml`:
```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
  mockito: ^5.4.4
  build_runner: ^2.4.9
```

### Test Setup
```dart
setUp(() {
  // Initialize PKR formatter for each test
  PKRFormatter.initialize(
    showSymbol: true,
    useThousandSeparator: true,
    decimalPlaces: 0,
  );
});
```

## Test Coverage Goals

### Current Coverage Targets
- **Models**: 90%+ coverage
- **Services**: 85%+ coverage
- **Providers**: 85%+ coverage
- **Utils**: 95%+ coverage
- **Overall**: 80%+ coverage

### Critical Areas
1. **PKR Currency Formatting**: 100% coverage
2. **Invoice Calculations**: 95% coverage
3. **Data Persistence**: 90% coverage
4. **Business Logic**: 85% coverage

## Test Data

### Pakistani Business Context
```dart
// Use realistic Pakistani business data
final testCustomer = Party(
  name: 'Karachi Electronics Store',
  email: 'info@karachielectronics.pk',
  phone: '+92-300-1234567',
  address: 'Saddar, Karachi, Pakistan',
  type: PartyType.customer,
);

final testProduct = Product(
  name: 'iPhone 14 Pro Max',
  price: 450000.0, // PKR
  category: 'Mobile Phones',
  description: 'Latest iPhone model',
);
```

### PKR Amount Test Cases
```dart
final testAmounts = [
  1000.0,        // Rs. 1,000
  10000.0,       // Rs. 10,000
  100000.0,      // Rs. 1,00,000
  1000000.0,     // Rs. 10 Lac
  10000000.0,    // Rs. 1 Crore
  125000.50,     // Rs. 1,25,000.50
];
```

## Mock Services

### Database Mocking
```dart
// Mock database for testing
class MockDatabaseHelper extends Mock implements DatabaseHelper {}

// Mock API responses
class MockApiService extends Mock implements ApiService {}
```

### Provider Mocking
```dart
// Mock providers for widget testing
class MockInvoiceProvider extends Mock implements InvoiceProvider {}
class MockInventoryProvider extends Mock implements InventoryProvider {}
```

## Performance Benchmarks

### PKR Formatting Performance
- **Target**: < 1ms per formatting operation
- **Bulk Operations**: < 100ms for 1000 operations
- **Memory Usage**: Minimal allocation during formatting

### Database Performance
- **Query Time**: < 100ms for typical queries
- **Insert Time**: < 50ms for single record
- **Bulk Operations**: < 500ms for 100 records

## Error Handling Tests

### Currency Formatting Errors
- Invalid number inputs
- Null value handling
- Extreme values (very large/small)
- Configuration edge cases

### Business Logic Errors
- Invalid invoice data
- Duplicate customer entries
- Inventory stock inconsistencies
- Database connection failures

## Accessibility Testing

### Screen Reader Support
- Currency amounts properly announced
- Navigation labels in Urdu/English
- Form field descriptions
- Button action descriptions

### Visual Accessibility
- Color contrast ratios
- Font size scalability
- Touch target sizes
- Focus indicators

## Continuous Integration

### Automated Testing
```yaml
# GitHub Actions workflow
- name: Run Tests
  run: |
    flutter test --coverage
    flutter test integration_test/

- name: Check Coverage
  run: |
    lcov --summary coverage/lcov.info
```

### Quality Gates
- All tests must pass
- Coverage above 80%
- No critical performance regressions
- Accessibility tests pass

## Test Maintenance

### Regular Updates
- Update test data with current Pakistani business context
- Verify PKR formatting with current standards
- Update integration tests for new features
- Maintain mock data consistency

### Documentation
- Keep test documentation current
- Document test failure troubleshooting
- Maintain performance benchmarks
- Update coverage reports

## Troubleshooting

### Common Issues
1. **PKR Formatting Tests Fail**:
   - Check formatter initialization
   - Verify test data format
   - Ensure locale settings

2. **Integration Tests Timeout**:
   - Check device/emulator performance
   - Verify network connectivity
   - Increase timeout values if needed

3. **Database Tests Fail**:
   - Ensure clean database state
   - Check test data setup
   - Verify mock configurations

---

**Next Steps**:
1. Implement remaining test files
2. Add widget tests for UI components
3. Create performance test suite
4. Set up automated test reporting
5. Add stress testing for large datasets