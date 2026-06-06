import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';
import '../service/printable_document.dart';

class PrintPreviewWidget extends StatelessWidget {
  final PrintableDocument document;
  final GlobalKey boundaryKey;
  final PaperSize paperSize;

  const PrintPreviewWidget({
    super.key,
    required this.document,
    required this.boundaryKey,
    this.paperSize = PaperSize.mm58,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[200],
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      child: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Card(
            elevation: 4,
            clipBehavior: Clip.antiAlias,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            child: RepaintBoundary(
              key: boundaryKey,
              child: document.buildPreview(paperSize.width.toDouble()),
            ),
          ),
        ),
      ),
    );
  }
}
