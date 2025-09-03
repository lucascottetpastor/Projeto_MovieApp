import '../core/constants.dart';

class Filme {
  final int id;
  final String titulo;
  final String? caminhoPoster;
  final String? dataLancamento;
  final String? sinopse;

  Filme({
    required this.id,
    required this.titulo,
    this.caminhoPoster,
    this.dataLancamento,
    this.sinopse,
  });

  int? get ano => (dataLancamento == null || dataLancamento!.isEmpty) ? null : int.tryParse(dataLancamento!.split('-').first);

  String? urlPoster([String base = BASE_IMAGENS]) => caminhoPoster == null ? null : '$base$caminhoPoster';

  factory Filme.fromJson(Map<String, dynamic> j) => Filme(
        id: j['id'],
        titulo: j['title'] ?? j['name'] ?? 'Sem título',
        caminhoPoster: j['poster_path'],
        dataLancamento: j['release_date'],
        sinopse: j['overview'],
      );
}

class DetalheFilme extends Filme {
  final double? notaMedia;
  final int? totalVotos;
  final String? idiomaOriginal;
  final int? duracao;
  final double? popularidade;

  DetalheFilme({
    required super.id,
    required super.titulo,
    super.caminhoPoster,
    super.dataLancamento,
    super.sinopse,
    this.notaMedia,
    this.totalVotos,
    this.idiomaOriginal,
    this.duracao,
    this.popularidade,
  });

  factory DetalheFilme.fromJson(Map<String, dynamic> j) => DetalheFilme(
        id: j['id'],
        titulo: j['title'] ?? j['name'] ?? 'Sem título',
        caminhoPoster: j['poster_path'],
        dataLancamento: j['release_date'],
        sinopse: j['overview'],
        notaMedia: (j['vote_average'] is num) ? (j['vote_average'] as num).toDouble() : null,
        totalVotos: j['vote_count'],
        idiomaOriginal: j['original_language'],
        duracao: j['runtime'],
        popularidade: (j['popularity'] is num) ? (j['popularity'] as num).toDouble() : null,
      );
}
