# pokemon_go
Um projeto iOS que simula de forma simples e humilde o pokemon go.

A idéia inicial era pra ser algo mais simples, com dados e arquivos estáticos, mas, por ser meu primeiro contato com a linguagem e com o ambiente quis me desafiar a fazer algo mais desafiador. Com esse pensamento, quebrei o app em algumas camadas para melhorar sua legibilidade dos arquivos (alguns estão lá mas nem usados são), preparei alguns structs que serviriam como modelo de dados da minha api, adaptei a lógica de persistência do core data para ser usada em conjunto com minhas funções assíncronas de serviço e toda lógica de interação com o mapview passou a trabalhar com os dados persistidos do banco de dados.

## Overview

Basicamente o projeto inicialmente realiza uma requisição aos servidores da pokeApi e recupera um número x de pokemons iniciais, não todos de cara e em breve explicarei o porquê. Durante esse fluxo de requisição, quando os dados chegam do lado do cliente, os mesmos são serializados e persistidos no banco de dados. Uma vez que nossos pokemons existirem no banco de dados, não precisaremos continuar fazendo requisições ao servidor, isso torna a aplicação mais rápida e prática. Com os dados recuperados e salvos no banco, o app se inicia e basicamente mostra a localização em tempo real do player e de tempos em tempos faz um summon de um pokemon pelas redondezas de onde o mesmo se encontra. Caso um pokemon esteja próximo, o usuário poderá capturá-lo, mas se estiver longe não.

A segunda área do app é a pokedex que é um bottom-sheet modal que lista todos os pokemons capturados e não capturados. Essa foi uma área que me desafiou, pois, em projetos androids eu utilizaria a biblioteca Glide para carregamento assíncrono de imagens, afinal, na tableCell da listagem precisaria pôr a imagem do pokemon. Foi aí que cheguei na Kingfisher, uma ótima biblioteca e considerada a sucessora do Glide quando o assunto é iOS. Rasgo elogios aqui para tal, pois, seu uso é muito simples e prático, coube perfeitamente pro contexto do meu projeto e me proporcionou chegar em um resultado bem legal. Uma outra lib a se pontuar é a OggDecoder, que basicamente serve para que eu possa converter o arquivo de áudio de pokemon para o tipo .wav reconhecido pelo AvFoundation 

Um último ponto se comentar foi a perfomance. Lembra que eu disse que o app recupera somente x pokemons inicialmente ? Pois é, a princípio era feito uma requisição para carregar todos os pokemons que a api pudesse retornar, porém, além dos trabalhos assíncronos de servidor, também existem os de persistência e acabou tornando esse processo de "download" mais demorado do que pensei inicialmente. No intuito de retirar essa espera e proporcionar uma experiência mais fluída ao usuário, percebi que a api trabalha com offsets e isso me fez chegar em uma solução bem bacana. Criei uma função assíncrona que funciona como um job que de tempos em tempos realiza a atualização de novos pokemons em segundo plano, sem afetar o usuário. De forma mais assertiva, o primeiro download recupera algo em torno de 150 pokemons, os salva no banco de dados e então inicia de fato a aplicação. Quando a tela é carregada, um job se inicia e busca de tempos em tempos um número x de pokemons, como a api possui uma lógica de offset, sempre obtenho em média novos 150 pokemons e salvo no banco de dados. O offset é equivalente à quantidade de pokemons existentes no banco de dados, então não corre o risco de pokemons duplicados ou algo do tipo. O fato é, quando o usuário estiver com todos os pokemons que a api puder retornar, esse job deixa é desativado. A lógica do job é interessante, pois, se forem adicionados novos 150 pokemons no servidor, somente esses serão precisos serem recuperados, legal, não?

Este projeto trabalha com:

- TableView;
- MapView;
- AvFoundation;
- OggDecoder;
- Kingfisher;
- Core Data;
- Consumo e tratamento de dados web;
- PokeApi;
