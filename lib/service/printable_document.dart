import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';
import 'printer_service.dart';

/// Interface base para qualquer objeto que possa ser impresso.
abstract class PrintableDocument {
  /// Constrói o layout que será exibido no preview e usado para gerar a imagem de impressão.
  /// O parâmetro [width] define a largura da bobina em pixels.
  Widget buildPreview(double width);

  /// Converte o documento em bytes ESC/POS usando um serviço de impressão e uma chave de renderização.
  /// O processamento pesado (rasterização da imagem para ESC/POS) é feito em um Isolate (compute).
  Future<List<int>> toEscPos(PrinterService service, GlobalKey boundaryKey) async {
    // Pequeno delay para garantir que o widget foi renderizado antes de capturar a imagem
    await Future.delayed(const Duration(milliseconds: 50));
    return await service.gerarBytesImpressao(boundaryKey);
  }
}

/// Helper para converter PaperSize em pixels e nomes legíveis
extension PaperSizeExt on PaperSize {
  double get width {
    if (this == PaperSize.mm58) return 384.0;
    if (this == PaperSize.mm80) return 576.0;
    return 384.0;
  }

  String get name {
    if (this == PaperSize.mm58) return '58mm';
    if (this == PaperSize.mm80) return '80mm';
    return value.toString();
  }
}

/// Componentes base que todas as impressões podem usar para manter consistência.
class PrintComponents {
  static Widget header(String title) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        divider(),
      ],
    );
  }

  static Widget divider() {
    return Container(
      height: 1,
      color: Colors.black,
      margin: const EdgeInsets.symmetric(vertical: 4),
    );
  }

  static Widget itemRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  static Widget section(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
    );
  }

  static Widget footer(String text) {
    return Column(
      children: [
        divider(),
        const SizedBox(height: 8),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
        ),
      ],
    );
  }
}
