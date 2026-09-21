# Curie POS — Jewelry Point of Sale

Curie POS is a Flutter application for multi-branch jewelry retailers in Myanmar. It provides a focused POS foundation with branch-aware sales, MMK pricing, product inventory, barcode-ready search, manual payment capture, and receipt-oriented transaction workflows.

## Current release

The first working release includes:

- A responsive dashboard with sales, cash, bank transfer, pending payment, low-stock, and recent transaction views.
- Multi-branch switching for Yangon, Mandalay, and Bago branches.
- Role-ready application shell for Super Admin, Branch Manager, Cashier, and Inventory Manager workflows.
- Product catalog with SKU, category, metal, purity, price, stock, and serialized-item metadata.
- POS cart with quantity controls, inventory checks, MMK formatting, and invoice numbering such as `YGN-20260921-000001`.
- Payment capture for cash, bank transfer, mobile wallet, card terminal, and cheque, including amount and reference fields.
- Light/dark mode and mobile-friendly Flutter UI.

The current app uses an in-memory repository so the UI can be demonstrated immediately. The data boundary is intentionally small and can be replaced with Supabase/REST repositories as the backend is implemented.

## Run locally

```bash
flutter pub get
flutter run
```

Run tests with:

```bash
flutter test
```

## Planned backend integration

The target production architecture is a centralized API with PostgreSQL and Prisma (or Supabase during the migration period). Each branch-scoped entity should include a branch identifier, with server-side authorization enforcing role access:

- Super Admin: all branches, users, settings, and global reports
- Branch Manager: one branch, payment/refund approvals, branch reports
- Cashier: sales, manual payments, and receipts
- Inventory Manager: stock, receiving, and transfers

Production payment records should include the method, integer MMK amount, reference, proof URL, approval state, receiver, approver, branch, and timestamps. Product images and payment proofs should be stored in object storage rather than in the database.

## Barcode and printing

USB scanners that act as keyboards are compatible with the product search field; the next hardware integration can focus the field automatically and submit on Enter. Browser print is the recommended first receipt implementation for 58mm, 80mm, and A4 templates. ESC/POS or a local print service can be added when direct thermal printing is required.

## Project structure

The current MVP entry point is `lib/main.dart`. As backend work starts, split the state and data boundary into feature modules such as `auth`, `branches`, `catalog`, `inventory`, `sales`, `payments`, and `reports`, with shared models and a repository interface under `core`.

## License

This project is currently distributed without a declared license. Add a license before accepting external contributions.
