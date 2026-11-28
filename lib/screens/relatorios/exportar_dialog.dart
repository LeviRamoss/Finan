import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Mostra um conteúdo exportável (CSV ou comprovante em texto) com botão
/// para copiar. Copiar para a área de transferência funciona em Android,
/// iOS, Web e desktop sem nenhum pacote extra; o usuário cola no Excel,
/// Google Planilhas, e-mail ou WhatsApp.
Future<void> mostrarExportacao(
  BuildContext context, {
  required String titulo,
  required String conteudo,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              conteudo,
              key: const Key('conteudo-exportado'),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
        FilledButton.icon(
          key: const Key('botao-copiar'),
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            await Clipboard.setData(ClipboardData(text: conteudo));
            if (!ctx.mounted) return;
            Navigator.pop(ctx);
            messenger.showSnackBar(
              const SnackBar(content: Text('Copiado. Cole no Excel, Planilhas ou e-mail.')),
            );
          },
          icon: const Icon(Icons.copy),
          label: const Text('Copiar'),
        ),
      ],
    ),
  );
}
