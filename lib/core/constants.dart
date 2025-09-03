const String CHAVE_API_TMDB = '9aad9f3e43175f6a46024d1115d5fb4f';
const String HOST = 'api.themoviedb.org';
const String BASE_IMAGENS = 'https://image.tmdb.org/t/p/w500';

const Map<String, String> ENDPOINTS = {
  'Populares': '/3/movie/popular',
  'Em cartaz': '/3/movie/now_playing',
  'Próximos': '/3/movie/upcoming',
  'Melhores avaliados': '/3/movie/top_rated',
  'Em alta (semana)': '/3/trending/movie/week',
};

const String ENDPOINT_PADRAO = 'Populares';


