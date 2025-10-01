# Assets Documentation

## Asset Structure for HisaabPlus v3.0 PKR Edition

### Directory Structure
```
assets/
├── images/          # App images and illustrations
├── icons/           # Custom app icons
└── logos/           # Company and app logos
```

## Required Assets

### 1. App Icons (`assets/icons/`)
- **app_icon.png** - Main app icon (1024x1024)
- **splash_icon.png** - Splash screen icon (512x512)
- **notification_icon.png** - Notification icon (256x256)
- **currency_icon.png** - PKR currency symbol icon
- **dashboard_icon.png** - Dashboard feature icon
- **invoice_icon.png** - Invoice feature icon
- **inventory_icon.png** - Inventory feature icon
- **reports_icon.png** - Reports feature icon

### 2. Brand Logos (`assets/logos/`)
- **hisaabplus_logo.png** - Main app logo
- **hisaabplus_logo_white.png** - White version for dark backgrounds
- **pakistan_flag.png** - Pakistani flag for localization
- **made_for_pakistan.png** - "Made for Pakistan" badge

### 3. Feature Images (`assets/images/`)
- **onboarding_business.png** - Business management illustration
- **onboarding_pkr.png** - PKR currency illustration
- **onboarding_ai.png** - AI assistant illustration
- **empty_state_invoice.png** - Empty invoice list illustration
- **empty_state_inventory.png** - Empty inventory illustration
- **empty_state_customers.png** - Empty customers illustration
- **success_illustration.png** - Success state illustration
- **error_illustration.png** - Error state illustration
- **backup_illustration.png** - Backup/sync illustration

### 4. Currency and Business Images
- **pkr_notes.png** - Pakistani rupee notes illustration
- **business_growth.png** - Business growth chart illustration
- **invoice_template.png** - Professional invoice template preview
- **pakistan_business.png** - Pakistani business context illustration

## Asset Guidelines

### Technical Specifications
- **Format**: PNG with transparency (preferred) or JPG
- **Quality**: High resolution for clarity
- **Optimization**: Compressed for app performance
- **Naming**: Use lowercase with underscores

### Design Guidelines
- **Color Scheme**: Match app's Pakistan-inspired colors
  - Primary: #00695C (Dark Teal)
  - Secondary: #4CAF50 (Success Green)
  - Accent: #E8F5E8 (Light Green)
- **Style**: Modern, professional, business-oriented
- **Context**: Pakistani business and cultural context
- **Consistency**: Maintain consistent visual style

### Size Recommendations
```
App Icons:
- app_icon.png: 1024x1024 (for stores)
- splash_icon.png: 512x512 (splash screen)
- feature_icons: 256x256 (UI elements)

Illustrations:
- onboarding: 800x600 (landscape)
- empty_states: 400x300 (smaller illustrations)
- feature_images: 600x400 (feature previews)

Logos:
- main_logo: 512x200 (wide format)
- square_logo: 256x256 (square format)
```

## Implementation in pubspec.yaml

The assets are already configured in `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/images/
    - assets/icons/
    - assets/logos/
```

## Usage in Code

```dart
// Loading images in Flutter
Image.asset('assets/images/onboarding_business.png')
Image.asset('assets/icons/app_icon.png')
Image.asset('assets/logos/hisaabplus_logo.png')

// Using in widgets
Container(
  decoration: BoxDecoration(
    image: DecorationImage(
      image: AssetImage('assets/images/pakistan_business.png'),
      fit: BoxFit.cover,
    ),
  ),
)
```

## Missing Assets Status

### Critical (App won't build without these):
- [ ] app_icon.png (launcher icon)
- [ ] splash_icon.png (splash screen)

### Important (UI will have broken images):
- [ ] hisaabplus_logo.png
- [ ] onboarding illustrations (if onboarding exists)
- [ ] empty state illustrations

### Optional (Enhanced UX):
- [ ] Feature-specific icons
- [ ] Business context illustrations
- [ ] Currency-related images

## Creating Assets

### Tools Recommended:
- **Vector Graphics**: Adobe Illustrator, Figma, Canva
- **Raster Graphics**: Photoshop, GIMP, Canva
- **Icon Generation**: Icon generators for multiple sizes
- **Optimization**: TinyPNG, ImageOptim

### Design Considerations:
- Use Pakistani cultural elements appropriately
- Ensure accessibility (good contrast ratios)
- Consider dark/light theme variations
- Make icons scalable and clear at small sizes
- Use professional, business-appropriate imagery

### Pakistani Business Context:
- Include recognizable Pakistani business elements
- Use appropriate colors (green theme for Pakistan)
- Consider Urdu text if applicable
- Show Pakistani currency context
- Reflect local business practices

## Next Steps

1. **Immediate**: Add placeholder assets to prevent build errors
2. **Short-term**: Create basic app icon and logo
3. **Medium-term**: Design complete illustration set
4. **Long-term**: Professional design review and optimization

---
**Note**: Assets significantly impact user experience and app store presentation. Investment in quality assets will improve user perception and app success.