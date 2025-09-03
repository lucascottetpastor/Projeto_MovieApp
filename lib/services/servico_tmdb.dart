import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants.dart';
import '../models/filme.dart';

typedef PaginacaoFilmes = ({List<Filme> itens, int totalPaginas});

class ServicoTmdb {
  final String chaveApi;
  final http.Client _cliente;

  ServicoTmdb({String? chaveApi, http.Client? cliente})
      : chaveApi = chaveApi ?? CHAVE_API_TMDB,
        _cliente = cliente ?? http.Client();

  Future<Map<String, dynamic>> _get(String caminho, Map<String, String> parametros) async {
    final uri = Uri.https(HOST, caminho, {
      'api_key': chaveApi,
      'language': 'pt-BR',
      'include_adult': 'false',
      ...parametros,
    });
    final resp = await _cliente.get(uri).timeout(const Duration(seconds: 10));
    if (resp.statusCode != 200) {
      throw Exception('Erro ${resp.statusCode}: ${resp.body}');
    }
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<PaginacaoFilmes> buscarFeed(String caminho, {int pagina = 1}) async {
    final data = await _get(caminho, {'page': '$pagina'});
    final resultados = (data['results'] as List).cast<Map<String, dynamic>>();
    final itens = resultados.map(Filme.fromJson).toList();
    final total = (data['total_pages'] as num?)?.toInt() ?? 1;
    return (itens: itens, totalPaginas: total);
  }

  Future<PaginacaoFilmes> buscarFilmes(String termo, {int pagina = 1}) async {
    final data = await _get('/3/search/movie', {'page': '$pagina', 'query': termo});
    final resultados = (data['results'] as List).cast<Map<String, dynamic>>();
    final itens = resultados.map(Filme.fromJson).toList();
    final total = (data['total_pages'] as num?)?.toInt() ?? 1;
    return (itens: itens, totalPaginas: total);
  }

  Future<DetalheFilme> obterDetalhe(int id) async {
    final data = await _get('/3/movie/$id', {});
    return DetalheFilme.fromJson(data);
  }
}
