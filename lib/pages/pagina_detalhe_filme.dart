import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/filme.dart';
import '../services/servico_tmdb.dart';

class PaginaDetalheFilme extends StatefulWidget {
  final int idFilme;
  final String titulo;
  final String heroi;
  const PaginaDetalheFilme({super.key, required this.idFilme, required this.titulo, required this.heroi});

  @override
  State<PaginaDetalheFilme> createState() => _PaginaDetalheFilmeState();
}

class _PaginaDetalheFilmeState extends State<PaginaDetalheFilme> {
  final _servico = ServicoTmdb();
  bool _carregando = true;
  String? _erro;
  DetalheFilme? _filme;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      _filme = await _servico.obterDetalhe(widget.idFilme);
    } catch (e) {
      _erro = '$e';
    } finally {
      setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = _filme;
    final poster = f?.urlPoster(BASE_IMAGENS);
    final ano = f?.ano == null ? '—' : f!.ano.toString();

    return Scaffold(
      appBar: AppBar(title: Text(widget.titulo)),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _erro != null
              ? Center(child: Text(_erro!))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (poster != null)
                        Center(
                          child: Hero(
                            tag: widget.heroi,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(poster, height: 360, fit: BoxFit.cover),
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Text(f?.titulo ?? 'Sem título', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          Chip(label: Text('Ano: $ano')),
                          Chip(label: Text('Nota: ${f?.notaMedia?.toStringAsFixed(1) ?? '—'}')),
                          Chip(label: Text('Votos: ${f?.totalVotos ?? '—'}')),
                          Chip(label: Text('Idioma: ${(f?.idiomaOriginal ?? '—').toUpperCase()}')),
                          if (f?.duracao != null) Chip(label: Text('Duração: ${f!.duracao} min')),
                          if (f?.popularidade != null) Chip(label: Text('Popularidade: ${f!.popularidade!.toStringAsFixed(0)}')),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text('Sinopse', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text((f?.sinopse?.trim().isNotEmpty ?? false) ? f!.sinopse! : 'Sem sinopse.'),
                    ],
                  ),
                ),
    );
  }
}
