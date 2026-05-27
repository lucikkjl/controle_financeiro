# App de Controle Financeiro

Este é um aplicativo de controle financeiro pessoal desenvolvido em Flutter, criado como Atividade Prática para a disciplina de Desenvolvimento Mobile. O objetivo do projeto é aplicar conceitos de persistência de dados locais utilizando o banco de dados SQLite em conjunto com o ORM Floor.

## Funcionalidades

- Gerenciamento de Lançamentos (CRUD): Adição, edição e exclusão de receitas e despesas com descrição, valor, data e vínculo com categorias.
- Leitura Reativa (StreamBuilder): A lista de lançamentos é atualizada automaticamente na interface sempre que há uma mudança no banco de dados.
- Filtros Personalizados: Opção para filtrar a exibição entre "Todos", "Receitas" ou "Despesas".
- Cálculo de Saldo (rawQuery): O total de receitas, despesas e o saldo final são calculados via SQL nativo diretamente no banco de dados.
- Integridade Referencial: Uso de Chaves Estrangeiras (Foreign Keys) para relacionar Categorias e Lançamentos (Relação 1:N).

## Tecnologias Utilizadas

- Flutter / Dart
- SQLite (via pacote sqflite)
- Floor ORM (para abstração do banco e criação de DAOs)
- Build Runner (para geração de código automático)

## Como executar o projeto

1. Clone este repositório no seu computador.
2. Abra o terminal na raiz do projeto e instale as dependências do Flutter:
   ```bash
   flutter pub get