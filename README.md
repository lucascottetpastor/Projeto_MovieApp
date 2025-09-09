# 🎬 CineRadar — Busca de Filmes

Aplicativo **Flutter** para pesquisar filmes usando a API do **The Movie Database**.  
Explore feeds (populares, em cartaz, melhores avaliados e em alta), busque por título, **ordene por ano** (e por **título** no empate), alterne entre **lista** e **grade**, pagine por rolagem e abra a **ficha do filme** com pôster e informações.

---

## 🚀 Funcionalidades
- **Feeds prontos**: Populares, Em cartaz, Melhores avaliados e Em alta (semana)  
- **Busca por título** com *debounce* (menos requisições)  
- **Ordenação** por ano e, em empate, por título  
- **Lista ↔ Grade** com um toque  
- **Paginação** por rolagem (carrega mais ao chegar ao fim)  
- **Pull-to-refresh** para atualizar rapidamente  
- **Detalhe do filme** com pôster, ano, nota, votos, idioma, duração e sinopse  
- **Animação Hero** no pôster (lista/grade → detalhe)  
- **Tratamento de erro/estado vazio** e indicador de carregamento

---

## 🔧 Tecnologias e Dependências
- **Linguagem**: Dart 3+  
- **Framework**: Flutter 3+
- **HTTP**: `http: ^1.2.2`  

---

## 🌐 API
**Feeds:** `/3/movie/popular`, `/3/movie/now_playing`, `/3/movie/top_rated`, `/3/trending/movie/week`  
**Busca:** `/3/search/movie?query=...`  
**Detalhe:** `/3/movie/{id}`  
**Imagens:** `https://image.tmdb.org/t/p/w500{poster_path}`  
**Parâmetros:** `language=pt-BR`, `include_adult=false`, `page=N`

---

## 🧠 Decisões de Implementação
**setState:** suficiente para poucas telas  
**Debounce** na busca para reduzir chamadas  
**Paginação** com `ScrollController`  
**Ordenação estável:** ano -> título



