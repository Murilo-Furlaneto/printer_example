# Flutter Printer Pro (ESC/POS)

Este projeto é um exemplo de como implementar um sistema de impressão térmico profissional utilizando Flutter, com foco em flexibilidade, performance e fidelidade visual.

## 🚀 Arquitetura do Sistema

A solução foi construída separando a lógica de negócio (o que imprimir) da lógica técnica (como imprimir).

### 1. `PrintableDocument` (A Interface)
Localizada em `lib/service/printable_document.dart`, esta classe abstrata define o contrato para qualquer documento que precise ser impresso.

*   **`buildPreview(double width)`**: Onde você desenha o cupom usando widgets Flutter padrão.
*   **`toEscPos()`**: Converte o widget renderizado em bytes ESC/POS de forma automática.
*   **`PrintComponents`**: Um conjunto de widgets base (header, divider, itemRow) para garantir que todos os seus cupons (Venda, Caixa, Pagamento) mantenham o mesmo padrão visual.

### 2. `PrinterService` (O Motor)
Localizado em `lib/service/printer_service.dart`, é responsável pela "mágica" técnica.
*   **Rasterização**: Transforma o Widget Flutter em uma imagem de alta resolução.
*   **Isolates (Threads)**: Utiliza `compute` para processar a conversão da imagem para o protocolo ESC/POS em uma thread separada, evitando travamentos na interface (Jank).
*   **Fidelidade**: Ao imprimir como imagem (raster), garantimos que o resultado na impressora seja idêntico ao que o usuário vê na tela, ignorando limitações de fontes internas da impressora.

### 3. `PrintPreviewWidget` (O Preview)
Um componente reutilizável que exibe o documento na tela exatamente como ele sairá na bobina, respeitando as larguras de 58mm (384px) ou 80mm (576px).

---

## 🛠️ Como implementar um novo documento

Para criar um novo tipo de impressão (ex: Comprovante de Pagamento), siga estes passos:

1.  Crie uma classe que estenda `PrintableDocument`.
2.  Implemente o método `buildPreview` usando os `PrintComponents`.

```dart
class PagamentoDocument extends PrintableDocument {
  @override
  Widget buildPreview(double width) {
    return Container(
      width: width,
      color: Colors.white,
      child: Column(
        children: [
          PrintComponents.header("COMPROVANTE"),
          PrintComponents.itemRow("Valor:", "R$ 50,00"),
          PrintComponents.footer("Obrigado!"),
        ],
      ),
    );
  }
}
```

## 📱 Como usar na UI (HomePage)

```dart
final GlobalKey _printKey = GlobalKey();

// Exibindo o preview
PrintPreviewWidget(
  document: meuDocumento,
  boundaryKey: _printKey,
  paperSize: PaperSize.mm58,
)

// Executando a impressão
void imprimir() async {
  final bytes = await meuDocumento.toEscPos(printerService, _printKey);
  if (bytes.isNotEmpty) {
    // Envie os bytes para o Bluetooth ou rede
  }
}
```

## 📦 Dependências Principais

*   `esc_pos_utils_plus`: Geração dos comandos ESC/POS.
*   `image`: Processamento de imagem para o formato raster da impressora.
*   `flutter`: Renderização dos widgets para captura de imagem.

---
*Dica: O uso de Isolates na conversão garante que seu app continue fluido mesmo processando cupons gigantes.*
