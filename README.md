# Sistema de Controle de Estoque

Aplicação desktop desenvolvida em **Object Pascal**, utilizando a IDE Lazarus e o banco de dados SQLite, com o objetivo de praticar desenvolvimento de software, manipulação de dados e operações SQL.

## Tecnologias utilizadas

- **Linguagem:** Object Pascal (Free Pascal)
- **IDE:** Lazarus
- **Banco de dados:** SQLite
- **Versionamento:** Git e GitHub

## Funcionalidades

- Cadastro de produtos.
- Listagem de produtos cadastrados.
- Exclusão de produtos.
- Armazenamento persistente de dados utilizando SQLite.
- Validação de campos obrigatórios.
- Validação de quantidade numérica e positiva.
- Identificação de produtos por código único.

## Estrutura do projeto

```text
sistema-estoque-lazarus/
├── sistema.lpi
├── sistema.lpr
├── sistema.ico
├── unit1.pas
├── unit1.lfm
└── .gitignore
```

## Banco de dados

O projeto utiliza SQLite para armazenar os produtos localmente.

A tabela `produtos` possui os seguintes campos:

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador único |
| codigo | TEXT | Código do produto |
| nome | TEXT | Nome do produto |
| quantidade | INTEGER | Quantidade em estoque |

## Como executar

1. Instale o [Lazarus IDE](https://www.lazarus-ide.org/).
2. Clone este repositório.
3. Abra o arquivo `sistema.lpi` no Lazarus.
4. Compile e execute o projeto.

O banco de dados SQLite é criado localmente durante a inicialização da aplicação.

## Objetivo

Este projeto foi desenvolvido como parte do meu processo de aprendizado em desenvolvimento de software, com foco em Object Pascal, lógica de programação, banco de dados relacionais e construção de aplicações desktop.


