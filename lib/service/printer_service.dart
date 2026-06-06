import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:image/image.dart' as img;

/// Dados necessários para processar a conversão ESC/POS em um Isolate
class _IsolateData {
  final Uint8List pngBytes;
  final PaperSize paperSize;
  final CapabilityProfile profile;

  _IsolateData(this.pngBytes, this.paperSize, this.profile);
}

class PrinterService {
  final CapabilityProfile profile;
  final PaperSize paperSize;

  PrinterService({
    required this.profile,
    required this.paperSize,
  });

  /// Transforma um Widget (através de sua GlobalKey) em comandos ESC/POS para a impressora.
  Future<List<int>> gerarBytesImpressao(GlobalKey boundaryKey) async {
    try {
      // 1. Captura o contexto e o RenderObject (Deve ser feito na Main Thread/UI Thread)
      final boundary = boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return [];

      // 2. Renderiza o Widget para uma imagem (Captura de pixels também na UI Thread)
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return [];
      
      Uint8List pngBytes = byteData.buffer.asUint8List();

      // 3. Executa o processamento pesado (Decodificação e Geração de Comandos) em um Isolate
      // Isso evita que a UI trave durante a conversão da imagem para raster.
      return await compute(_processarEscPosIsolate, _IsolateData(pngBytes, paperSize, profile));
    } catch (e) {
      debugPrint("Erro ao gerar bytes de impressão: $e");
      return [];
    }
  }

  /// Função estática que roda no Isolate
  static List<int> _processarEscPosIsolate(_IsolateData data) {
    try {
      // 1. Decodifica usando o pacote 'image' (Operação pesada)
      img.Image? imagemDecodificada = img.decodeImage(data.pngBytes);
      if (imagemDecodificada == null) return [];

      // 2. Prepara o gerador ESC/POS
      final generator = Generator(data.paperSize, data.profile);
      List<int> bytes = [];

      // 3. Gera os comandos de imagem raster (Operação pesada de loop de pixels)
      bytes += generator.imageRaster(imagemDecodificada, align: PosAlign.center);
      bytes += generator.feed(2); 
      bytes += generator.cut();

      return bytes;
    } catch (e) {
      return [];
    }
  }
}
