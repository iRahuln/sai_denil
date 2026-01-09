# Billing & Expense Management App

A mobile-first Flutter application for small businesses (lighting/decor shops) to generate GST-compliant invoices and track expenses.

## Features

### Invoice Generation (PRD Compliant)
- **Two Invoice Templates**: Sai Lighting GST Invoice & Yashi Decors Invoice
- **Template Selection Flow**: Choose template before data entry
- **GST-Compliant Forms**: 
  - Customer details (name, address, GSTIN, state code)
  - Multiple line items with HSN/SAC codes
  - Real-time tax calculations (CGST/SGST for intrastate, IGST for interstate)
  - Configurable tax rate (default 18%)
- **Sequential Invoice Numbers**: Persisted across restarts
- **PDF Generation**: Pixel-perfect templates with embedded fonts
- **Share/Print**: Built-in PDF preview with sharing

### Bill History
- Chronological list (most recent first)
- Shows: Invoice number, customer name, date, total amount
- View PDF and share
- Soft delete functionality

### Expense Tracking
- Simple entry: Amount, Description, Date
- Date defaults to current day
- Monthly total displayed
- Delete functionality

## Home Screen
Four primary actions (one tap access):
1. **Generate Bill** → Template Selection → Invoice Form → PDF Preview
2. **Bill History** → View/Share past invoices
3. **Add Expense** → Quick expense entry
4. **Expense History** → View all expenses with monthly total

## Tech Stack
- **Flutter** with Material Design 3
- **Hive** for local data persistence
- **Provider** for state management
- **pdf** package for PDF generation
- **printing** package for preview/share

## Project Structure
```
lib/
├── main.dart                 # App entry point
├── models/
│   ├── bill_model.dart       # GST-compliant invoice model
│   └── expense_model.dart    # Simple expense model
├── screens/
│   ├── home_screen.dart      # 4 primary actions
│   ├── template_selection_screen.dart
│   ├── invoice_form_screen.dart
│   ├── history_screen.dart
│   ├── add_expense_screen.dart
│   └── expense_history_screen.dart
├── services/
│   └── bill_service.dart     # Business logic & persistence
└── widgets/
    └── bill_pdf_generator.dart
```

## Assets
- `bills/SAI_GST.jpg` - Sai Lighting template background
- `bills/yashi_decors.jpg` - Yashi Decors template background

## Running the App
```bash
flutter pub get
flutter run
```

## PRD Compliance Status
- ✅ Home screen with exactly 4 actions
- ✅ Template selection before data entry
- ✅ Two invoice templates (Sai Lighting, Yashi Decors)
- ✅ GST-compliant invoice forms
- ✅ Sequential invoice numbers (persisted)
- ✅ Line items with HSN/SAC codes
- ✅ Real-time tax calculations
- ✅ PDF generation with fixed layouts
- ✅ Bill history with required fields
- ✅ Simple expense tracking (no categories/tags)
- ✅ Expense history with monthly total
- ✅ Local data storage (Hive)
- ✅ Offline functionality
- ✅ Shallow navigation structure
