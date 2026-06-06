import 'package:flutter/material.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import '../service/printer_service.dart';
import '../service/printable_document.dart';
import '../service/documents/venda_document.dart';
import '../service/documents/caixa_document.dart';
import '../widget/print_preview_widget.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey _printKey = GlobalKey();
  
  // Configuração da impressora (Simulando uma troca dinâmica)
  PaperSize _paperSize = PaperSize.mm58;
  
  late PrinterService _printerService;

  // Documentos de exemplo
  final vendaExemplo = VendaDocument(
    numeroVenda: "4508",
    itens: [
      ItemVenda("Cerveja Artesanal IPA", 2, 18.90),
      ItemVenda("Porção de Batata", 1, 35.00),
      ItemVenda("Suco Natural 500ml", 3, 12.00),
      ItemVenda("Hambúrguer Gourmet", 1, 45.00),
    ],
    total: 153.80,
  );

  final caixaExemplo = CaixaDocument(
    operador: "Carlos Alberto",
    saldoInicial: 200.00,
    entradas: 1250.50,
    saidas: 150.25,
    saldoFinal: 1300.25,
  );

  dynamic _documentoAtual;

  @override
  void initState() {
    super.initState();
    _documentoAtual = vendaExemplo;
    _initPrinterService();
  }

  void _initPrinterService() async {
    final profile = await CapabilityProfile.load();
    setState(() {
      _printerService = PrinterService(
        profile: profile,
        paperSize: _paperSize,
      );
    });
  }

  void _imprimir() async {
    final bytes = await _documentoAtual.toEscPos(_printerService, _printKey);
    if (bytes.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Sucesso! Comandos gerados para ${_paperSize.name} (${bytes.length} bytes)"),
          backgroundColor: Colors.green,
        ),
      );
      print("Comandos ESC/POS gerados com sucesso para ${_paperSize.name}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Impressão Pro"),
        actions: [
          // Seletor de Tamanho de Papel
          DropdownButton<PaperSize>(
            value: _paperSize,
            underline: const SizedBox(),
            items: const [
              DropdownMenuItem(value: PaperSize.mm58, child: Text("58mm")),
              DropdownMenuItem(value: PaperSize.mm80, child: Text("80mm")),
            ],
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  _paperSize = val;
                  _initPrinterService();
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: _imprimir,
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: SegmentedButton<dynamic>(
              segments: const [
                ButtonSegment(value: 'venda', label: Text("Venda"), icon: Icon(Icons.shopping_cart)),
                ButtonSegment(value: 'caixa', label: Text("Caixa"), icon: Icon(Icons.account_balance_wallet)),
              ],
              selected: {_documentoAtual == vendaExemplo ? 'venda' : 'caixa'},
              onSelectionChanged: (newSelection) {
                setState(() {
                  _documentoAtual = newSelection.first == 'venda' ? vendaExemplo : caixaExemplo;
                });
              },
            ),
          ),
          Expanded(
            child: PrintPreviewWidget(
              document: _documentoAtual,
              boundaryKey: _printKey,
              paperSize: _paperSize,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                Text(
                  "Visualizando em ${_paperSize.name}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text(
                  "O preview acima respeita a largura da bobina selecionada.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
