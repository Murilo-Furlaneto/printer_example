import 'package:flutter/material.dart';
import '../printable_document.dart';

class CaixaDocument extends PrintableDocument {
  final String operador;
  final double saldoInicial;
  final double entradas;
  final double saidas;
  final double saldoFinal;

  CaixaDocument({
    required this.operador,
    required this.saldoInicial,
    required this.entradas,
    required this.saidas,
    required this.saldoFinal,
  });

  @override
  Widget buildPreview(double width) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrintComponents.header("FECHAMENTO DE CAIXA"),
          PrintComponents.itemRow("Operador:", operador),
          PrintComponents.itemRow("Data:", DateTime.now().toString().substring(0, 16)),
          PrintComponents.divider(),
          PrintComponents.itemRow("Saldo Inicial:", "R\$ ${saldoInicial.toStringAsFixed(2)}"),
          PrintComponents.itemRow("Entradas (+):", "R\$ ${entradas.toStringAsFixed(2)}"),
          PrintComponents.itemRow("Saídas (-):", "R\$ ${saidas.toStringAsFixed(2)}"),
          PrintComponents.divider(),
          PrintComponents.itemRow("SALDO FINAL:", "R\$ ${saldoFinal.toStringAsFixed(2)}", bold: true),
          const SizedBox(height: 20),
          PrintComponents.footer("Relatório gerado pelo sistema."),
        ],
      ),
    );
  }
}
