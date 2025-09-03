import 'dart:async';
import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/filme.dart';
import '../services/servico_tmdb.dart';
import 'pagina_detalhe_filme.dart';
import 'pagina_sobre.dart';

class PaginaBusca extends StatefulWidget {
  const PaginaBusca({super.key});
  @override
  State<PaginaBusca> createState() => _PaginaBuscaState();
}

class _PaginaBuscaState extends State<PaginaBusca> {
  final _campo = TextEditingController();
  final _rolagem = ScrollController();
  final _servico = ServicoTmdb();

  bool _carregando = false;
  bool _carregandoMais = false;
  String? _erro;
  List<Filme> _itens = [];

  String _endpointSelecionado = ENDPOINT_PADRAO;
  String _modo = 'feed';
  String _termo = '';

  bool _ascendenteAno = true;

  bool _grid = false;

  int _paginaAtual = 1;
  int _totalPaginas = 1;

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _rolagem.addListener(_infinito);
    _carregarEndpoint(resetar: true);
  }

  void _infinito() async {
    if (_rolagem.position.pixels >= _rolagem.position.maxScrollExtent - 300) {
      if (!_carregandoMais && _paginaAtual < _totalPaginas) {
        await _carregarMais();
      }
    }
  }

  @override
  void dispose() {
    _campo.dispose();
    _rolagem.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _carregarEndpoint({bool resetar = false}) async {
    if (resetar) {
      setState(() {
        _modo = 'feed';
        _paginaAtual = 1;
        _totalPaginas = 1;
        _itens = [];
        _erro = null;
      });
    }
    setState(() => _carregando = true);
    try {
      final caminho = ENDPOINTS[_endpointSelecionado]!;
      final res = await _servico.buscarFeed(caminho, pagina: _paginaAtual);
      _totalPaginas = res.totalPaginas;
      if (_paginaAtual == 1) {
        _itens = res.itens;
      } else {
        _itens.addAll(res.itens);
      }
      _aplicarFiltrosOrdenacao();
      if (_itens.isEmpty) _erro = 'Sem resultados para exibir.';
      setState(() {});
    } catch (e) {
      setState(() => _erro = '$e');
    } finally {
      setState(() => _carregando = false);
    }
  }

  Future<void> _buscar({bool resetar = true}) async {
    if (_termo.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Digite algo para buscar')));
      return;
    }
    if (resetar) {
      setState(() {
        _modo = 'search';
        _paginaAtual = 1;
        _totalPaginas = 1;
        _itens = [];
        _erro = null;
      });
    }
    setState(() => _carregando = true);
    try {
      final res = await _servico.buscarFilmes(_termo.trim(), pagina: _paginaAtual);
      _totalPaginas = res.totalPaginas;
      if (_paginaAtual == 1) {
        _itens = res.itens;
      } else {
        _itens.addAll(res.itens);
      }
      _aplicarFiltrosOrdenacao();
      if (_itens.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nenhum filme encontrado')));
      }
      setState(() {});
    } catch (e) {
      setState(() => _erro = '$e');
    } finally {
      setState(() => _carregando = false);
    }
  }

  Future<void> _carregarMais() async {
    _carregandoMais = true;
    _paginaAtual++;
    try {
      if (_modo == 'feed') {
        await _carregarEndpoint();
      } else {
        await _buscar(resetar: false);
      }
    } finally {
      _carregandoMais = false;
    }
  }

  void _aplicarFiltrosOrdenacao() {
  var lista = List<Filme>.from(_itens);
  lista.sort((a, b) {
    final ay = a.ano ?? 99999;
    final by = b.ano ?? 99999;
    final cmp = _ascendenteAno ? ay.compareTo(by) : by.compareTo(ay);
    if (cmp != 0) return cmp;
    return a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase());
  });
  _itens = lista;
}


  @override
  Widget build(BuildContext context) {
    final itensDropdown = ENDPOINTS.keys.map((e) => DropdownMenuItem<String>(value: e, child: Text(e))).toList();
    final mostrarFab = _rolagem.hasClients && _rolagem.position.pixels > 400;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CineRadar'),
        actions: [
          IconButton(
            tooltip: _ascendenteAno ? 'Ordenar por ano (desc)' : 'Ordenar por ano (asc)',
            icon: Icon(_ascendenteAno ? Icons.arrow_upward : Icons.arrow_downward),
            onPressed: () {
              setState(() {
                _ascendenteAno = !_ascendenteAno;
                _aplicarFiltrosOrdenacao();
              });
            },
          ),
          IconButton(
            tooltip: _grid ? 'Ver como lista' : 'Ver como grade',
            icon: Icon(_grid ? Icons.view_list_rounded : Icons.grid_view_rounded),
            onPressed: () => setState(() => _grid = !_grid),
          ),
          IconButton(
            tooltip: 'Sobre',
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PaginaSobre())),
          ),
        ],
      ),
      floatingActionButton: mostrarFab
          ? FloatingActionButton(
              onPressed: () => _rolagem.animateTo(0, duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic),
              child: const Icon(Icons.arrow_upward),
            )
          : null,
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: _endpointSelecionado,
              items: itensDropdown,
              decoration: InputDecoration(
                labelText: 'Feed inicial',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              onChanged: (v) async {
                if (v == null) return;
                _endpointSelecionado = v;
                await _carregarEndpoint(resetar: true);
              },
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _campo,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Digite o nome do filme...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (t) {
                _termo = t;
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 450), () {
                  if (_termo.trim().isNotEmpty) {
                    FocusScope.of(context).unfocus();
                    _buscar(resetar: true);
                  }
                });
              },
              onSubmitted: (_) {
                _termo = _campo.text;
                FocusScope.of(context).unfocus();
                _buscar(resetar: true);
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _carregando
                        ? null
                        : () {
                            _termo = _campo.text;
                            FocusScope.of(context).unfocus();
                            _buscar(resetar: true);
                          },
                    icon: const Icon(Icons.search),
                    label: const Text('Buscar'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _carregando
                        ? null
                        : () async {
                            FocusScope.of(context).unfocus();
                            _campo.clear();
                            _termo = '';
                            await _carregarEndpoint(resetar: true);
                          },
                    icon: const Icon(Icons.home_outlined),
                    label: const Text('Início'),
                  ),
                ),
              ],
            ),
            if (_carregando) const LinearProgressIndicator(),
            if (_erro != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_erro!, style: const TextStyle(color: Colors.red))),
                    TextButton(
                      onPressed: () {
                        if (_modo == 'feed') {
                          _carregarEndpoint(resetar: true);
                        } else {
                          _buscar(resetar: true);
                        }
                      },
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  if (_modo == 'feed') {
                    await _carregarEndpoint(resetar: true);
                  } else {
                    await _buscar(resetar: true);
                  }
                },
                child: _itens.isEmpty && !_carregando && _erro == null
                    ? const _Vazio()
                    : _grid
                        ? GridView.builder(
                            controller: _rolagem,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              childAspectRatio: 0.56,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                            ),
                            itemCount: _itens.length + (_paginaAtual < _totalPaginas ? 1 : 0),
                            itemBuilder: (context, i) {
                              if (i >= _itens.length) return const _CarregandoMais();
                              final f = _itens[i];
                              return _ItemGradeFilme(filme: f);
                            },
                          )
                        : ListView.builder(
                            controller: _rolagem,
                            itemCount: _itens.length + (_paginaAtual < _totalPaginas ? 1 : 0),
                            itemBuilder: (context, i) {
                              if (i >= _itens.length) return const _CarregandoMais();
                              final f = _itens[i];
                              return _ItemListaFilme(filme: f);
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Vazio extends StatelessWidget {
  const _Vazio();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Opacity(
        opacity: 0.8,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.local_movies_outlined, size: 64),
            SizedBox(height: 10),
            Text('Sem resultados para exibir'),
          ],
        ),
      ),
    );
  }
}

class _CarregandoMais extends StatelessWidget {
  const _CarregandoMais();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _ItemListaFilme extends StatelessWidget {
  final Filme filme;
  const _ItemListaFilme({required this.filme});

  @override
  Widget build(BuildContext context) {
    final poster = filme.urlPoster(BASE_IMAGENS);
    final heroi = 'poster_${filme.id}';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: poster == null
            ? Container(
                width: 40,
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(6)),
                child: const Icon(Icons.local_movies_outlined),
              )
            : Hero(
                tag: heroi,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.network(poster, width: 40, height: 60, fit: BoxFit.cover),
                ),
              ),
        title: Text(filme.titulo),
        subtitle: Text('Ano: ${filme.ano ?? '—'}'),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PaginaDetalheFilme(idFilme: filme.id, titulo: filme.titulo, heroi: heroi),
          ),
        ),
      ),
    );
  }
}

class _ItemGradeFilme extends StatelessWidget {
  final Filme filme;
  const _ItemGradeFilme({required this.filme});

  @override
  Widget build(BuildContext context) {
    final poster = filme.urlPoster(BASE_IMAGENS);
    final heroi = 'poster_${filme.id}';

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaginaDetalheFilme(idFilme: filme.id, titulo: filme.titulo, heroi: heroi),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: poster == null
                ? Container(
                    decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.local_movies_outlined, size: 48),
                  )
                : Hero(
                    tag: heroi,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(poster, fit: BoxFit.cover),
                    ),
                  ),
          ),
          const SizedBox(height: 6),
          Text(filme.titulo, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium),
          Text('Ano: ${filme.ano ?? '—'}', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
