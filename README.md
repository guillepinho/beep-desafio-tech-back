# Hacker News API

Essa é uma API para o teste de Desafio Técnico da Beep, que permite interagir com o Hacker News API.

# Endpoints

## GET /stories
>Retorna uma lista com as top 15 histórias recentes no Hacker News.

## GET /stories/search
>Retorna uma lista com 10 histórias mais recentes que possuem match com o termo de busca no Hacker News.
#### Parameters
* `query`: O termo de busca.

## GET /stories/:id
>Retorna informações de uma história em específico, bem como os comentários mais relevantes (mais de vinte palavras).


## Respostas
> A API retorna um JSON com os dados requisitados, sempre no formato: `{ data: content }`.

## Errors
> Se ocorrer algum erro, a API irá retornar um JSON de resposta com mais informações sobre o erro encontrado, sempre no formato: `{ error: }`.
