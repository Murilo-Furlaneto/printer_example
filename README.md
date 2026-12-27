# printer_example — Flutter Thermal Printing (ESC/POS)

A Flutter example of a professional thermal-printing flow for ESC/POS printers: receipts are designed as regular Flutter widgets, previewed on screen exactly as they will look on paper, rasterized, converted to ESC/POS bytes off the UI thread, and sent to the printer.

## Why this exists

Point-of-sale and self-service kiosk apps live or die by their receipt. Hand-building ESC/POS byte streams for every document (sale, cash register, payment) is error-prone, hard to preview, and easy to break when the layout changes. This project separates **what to print** (a Flutter widget) from **how to print it** (rasterization + ESC/POS conversion + transport), so a new document is just a new widget — and what you see in the preview is what comes out of the printer.

## Features

- **Widget-based documents** — receipts are built with standard Flutter widgets through a `PrintableDocument` contract (`buildPreview(width)` + `toEscPos()`)
- **True-to-paper preview** — `PrintPreviewWidget` renders the document on screen respecting the paper width before anything is printed
- **Shared print components** — `PrintComponents` provides reusable building blocks (header, divider, item row) so every receipt keeps the same visual standard
- **Raster printing** — the widget is rendered to a high-resolution image and printed as raster, guaranteeing the paper output matches the preview (fonts, alignment and spacing included)
- **Off-thread conversion** — image-to-ESC/POS conversion runs with `compute` (isolate), so printing never janks the UI
- **Printer configuration** — connection settings are managed and persisted by the services layer (`printer_connection_manager.dart`, `printer_storage_service.dart`)
- **Receipt & test-page builders** — dedicated builders for receipts and a printer test page (`receipt_builder.dart`, `test_page_builder.dart`) to validate a printer setup

## Tech stack

| Area | Choice |
| --- | --- |
| Framework | Flutter / Dart (SDK `^3.7.2`) |
| ESC/POS generation | `esc_pos_utils_plus` |
| Image processing | `image` |
| Concurrency | Dart isolates via `compute` |
| Linting | `flutter_lints` |

## Architecture

```
lib/
├── main.dart                  # App entry point
├── service/
│   ├── printable_document.dart        # Document contract: buildPreview() + toEscPos()
│   ├── printer_service.dart           # Rasterization + ESC/POS conversion (isolate)
│   ├── printer_connection_manager.dart# Printer connection handling
│   ├── printer_storage_service.dart   # Persisted printer configuration
│   ├── receipt_builder.dart           # Receipt document builder
│   └── test_page_builder.dart         # Printer test page builder
├── ui/
│   └── home_page.dart         # Example screen: configure, preview, print
└── widget/
    └── print_preview_widget.dart      # On-screen paper preview
```

### Key technical decisions

1. **Print as raster, not as text commands.** ESC/POS text mode varies wildly between printer models (code pages, fonts, column widths). Rendering the receipt as an image makes the output deterministic across printers — the trade-off is a larger payload, which is acceptable for receipts.
2. **Documents are widgets.** Designers and developers iterate on the receipt with the same tools as the rest of the app, and the preview cannot drift from the printed result because both come from the same widget tree.
3. **Conversion off the UI thread.** Raster-to-ESC/POS encoding is CPU-heavy; running it in an isolate with `compute` keeps the checkout flow responsive while a receipt is being prepared.
4. **One contract per document.** `PrintableDocument` forces every printable (sale, payment, test page) through the same preview/convert pipeline, so adding a document never touches the printing engine.

## How to run

Prerequisites: Flutter SDK (Dart `^3.7.2`) and an ESC/POS thermal printer reachable from the device/emulator for real printing (the preview works without one).

```bash
git clone https://github.com/Murilo-Furlaneto/printer_example.git
cd printer_example
flutter pub get
flutter run
```

Then configure the printer in the app, open the preview, print the test page to validate the setup, and print a receipt.

## Adding a new document

1. Create a class extending `PrintableDocument`.
2. Implement `buildPreview(width)` composing `PrintComponents` (header, dividers, item rows) and your own widgets.
3. Reuse the inherited `toEscPos()` conversion and send the bytes through the printer services — no changes to the engine needed.

## Author

**Murilo Furlaneto** — Flutter Developer · Mobile Engineer
[LinkedIn](https://linkedin.com/in/murilo-furlaneto-aaab66246) · [GitHub](https://github.com/Murilo-Furlaneto)
