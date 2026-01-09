# 📄 Billing & Expense Management App – Product Requirements Document (PRD)

## 1. Product Vision

This application is a mobile-first Flutter application built for small businesses that issue printed-style invoices and want the same layout reproduced digitally without deviation. The system must generate GST-compliant invoices using fixed, predesigned templates and allow users to track basic business expenses.

The defining principle of this product is layout fidelity. Every generated PDF must visually match the physical invoice format already in use by the business. The application does not attempt to redesign or modernize invoices. It reproduces them exactly.

This document is intentionally strict. Any implementation that diverges from these requirements should be considered incorrect rather than incomplete.

---

## 2. Intended Users

The application is designed for small, owner-operated businesses such as lighting or decor shops. Users are assumed to have minimal interest in accounting software complexity and expect the application to behave like a digital version of their existing billing book.

The application targets a single business entity with one GST registration. All data is expected to be stored locally on the device.

---

## 3. Home Screen Requirements

The home screen must present exactly four primary actions. No additional widgets, dashboards, or summary cards are permitted.

The four actions are:

* Generate Bill
* Bill History
* Add Expense
* Expense History

Each action must be clearly accessible and require no more than one tap from the home screen.

---

## 4. Invoice Generation Module

### 4.1 Invoice Templates

The application must support multiple predefined invoice templates. Each template represents a fixed layout derived from an existing physical or PDF invoice design.

Initially supported templates include:

* Sai Lighting GST Invoice (based on the provided image)
* Yashi Decors Invoice (based on the provided PDF)

The system must be designed so that additional templates can be added in the future without modifying existing template logic or data.

Invoice templates are immutable. Users must not be allowed to alter layouts, spacing, fonts, or field positions.

---

### 4.2 Template Selection Flow

When generating a bill, the user must first select one of the available invoice templates. After a template is selected, the application must open a data entry form specifically designed for that template.

Each template must have its own form structure. A single generic invoice form is not acceptable.

---

### 4.3 Invoice Data Entry Forms

Each invoice form must collect all information required to populate the selected template. Common information includes invoice metadata, customer details, and line items.

Invoice metadata includes invoice number and invoice date. Invoice numbers must be generated sequentially and must persist across application restarts.

Customer information includes name, address, GSTIN if applicable, and state code.

Line items must support multiple rows. Each row includes a description of goods or services, HSN or SAC code, quantity, rate, and amount. The amount must be calculated automatically based on quantity and rate.

The form must calculate subtotal and applicable taxes in real time. Tax calculation must follow GST rules. Invoices issued within the same state must apply CGST and SGST. Invoices issued to a different state must apply IGST.

The default tax rate must be configurable but initially set to eighteen percent.

---

### 4.4 PDF Generation Requirements

The application must generate invoices as true PDF documents. The PDF must be constructed programmatically and must not rely on screenshots or image captures of UI widgets.

All invoice fields must be placed at fixed positions on the PDF canvas. These positions are defined per template and must not vary based on screen size or device resolution.

Fonts used in the PDF must be embedded to ensure visual consistency across devices.

The generated PDF must match the corresponding physical invoice layout within a margin of one pixel.

---

### 4.5 Invoice Output and Sharing

After generation, the invoice must be previewable within the application. Users must be able to share the PDF using standard sharing mechanisms such as messaging or email applications.

Every generated invoice must be saved automatically to the bill history.

---

## 5. Bill History Module

The bill history must display a chronological list of all generated invoices. The most recent invoices must appear first.

Each entry in the history must display the invoice number, customer name, invoice date, and total amount.

Users must be able to open any invoice to view its PDF and share it again. Deletion of invoices, if supported, must not remove the underlying file immediately and should be handled as a soft delete.

---

## 6. Expense Tracking Module

### 6.1 Adding Expenses

The expense tracking feature is intentionally minimal. Users must be able to record expenses by entering an amount, a short description, and a date. The date must default to the current day.

No expense categories, tags, or advanced analytics are permitted in the initial version.

---

### 6.2 Expense History

The expense history must display a list of all recorded expenses in descending order by date. A simple monthly total may be displayed at the top of the list.

---

## 7. Data Storage Requirements

All application data must be stored locally on the device using a persistent database solution.

Invoice records must store invoice metadata, the selected template, a complete snapshot of the entered invoice data, and the path to the generated PDF file.

Expense records must store amount, description, and date.

---

## 8. State Management and Logic Separation

Business logic, calculations, and data persistence must not be implemented inside UI widgets. The user interface must be responsible only for data input and presentation.

All calculations, invoice numbering, tax logic, and database interactions must be handled in dedicated logic layers.

---

## 9. Navigation Structure

The navigation structure must be shallow and predictable. Users must be able to reach any primary function within one or two taps from the home screen.

No nested navigation flows beyond those required to generate and preview invoices are permitted.

---

## 10. Non Functional Requirements

The application must function fully without an internet connection. PDF generation must complete within a reasonable time and must not block the user interface. Validation errors must be clearly communicated to the user.

The application must not crash when line items are empty or partially filled.

---

## 11. Acceptance Criteria

The application will be considered acceptable only if the generated PDF invoices are visually indistinguishable from the provided physical or PDF invoice templates.

Any deviation in layout, spacing, or structure constitutes a failure to meet requirements.

---

## 12. Scope Limitations

The following features are explicitly out of scope for the initial version: multiple businesses, cloud synchronization, accounting exports, and advanced reporting.

---

## 13. Closing Statement

This application exists to replicate a real-world billing process with digital precision. It prioritizes accuracy, predictability, and stability over flexibility or aesthetic experimentation.

If a feature does not directly support invoice generation or expense recording, it does not belong in this version of the product.
