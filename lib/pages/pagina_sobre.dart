import 'package:flutter/material.dart';

class PaginaSobre extends StatelessWidget {
  const PaginaSobre({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre')),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(
            'Desenvolvido por: Lucas Cottet Pastor',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.black54),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: const [
            Text(
              'Informações',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text(
              'Aplicativo Flutter que consome a API do The Movie Database. '
              'Lista feeds, permite buscar por título, ordenar, paginar e ver detalhes.',
            ),
            SizedBox(height: 16),
            Text('Aplicação fictícia sem fins lucrativos e comerciais.'),
          ],
        ),
      ),
    );
  }
}
