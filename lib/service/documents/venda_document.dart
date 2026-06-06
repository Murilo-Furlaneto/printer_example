import 'package:flutter/material.dart';
import '../printable_document.dart';

class ItemVenda {
  final String nome;
  final int quantidade;
  final double preco;

  ItemVenda(this.nome, this.quantidade, this.preco);
}

class VendaDocument extends PrintableDocument {
  final String numeroVenda;
  final List<ItemVenda> itens;
  final double total;

  VendaDocument({
    required this.numeroVenda,
    required this.itens,
    required this.total,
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
          PrintComponents.header("CUPOM DE VENDA"),
          Text("Venda: #$numeroVenda", textAlign: TextAlign.center),
          const SizedBox(height: 10),
          PrintComponents.section("ITENS"),
          ...itens.map((item) => PrintComponents.itemRow(
                "${item.quantidade}x ${item.nome}",
                "R\$ ${(item.quantidade * item.preco).toStringAsFixed(2)}",
              )),
          PrintComponents.divider(),
          PrintComponents.itemRow("TOTAL", "R\$ ${total.toStringAsFixed(2)}", bold: true),
          const SizedBox(height: 20),
          PrintComponents.footer("Obrigado pela preferência!"),
        ],
      ),
    );
  }
}
