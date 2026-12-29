
unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, SQLite3Conn, SQLDB, Forms, Controls, Graphics,
  Dialogs, StdCtrls, Menus, ExtCtrls;

type

  { TForm1 }

  TForm1 = class(TForm)
    btnCadastrar: TButton;
    btnExcluir: TButton;
    editCodigo: TEdit;
    editNome: TEdit;
    editQuantidade: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    listarProdutos: TListBox;
    ConexaoSQLite: TSQLite3Connection;
    SQLQuery1: TSQLQuery;
    Transacao: TSQLTransaction;


    procedure btnCadastrarClick(Sender: TObject);
    procedure editCodigoChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);

  private

  procedure InicializarBanco;
  procedure AtualizarLista;

  public


  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}





{ CADASTRAR }


procedure TForm1.btnCadastrarClick(Sender: TObject);
var
  codigo: string;
  nome: string;
  quantidade: integer;

begin
  // Verificar campos vazios
  if (Trim(editCodigo.Text) = '') or
     (Trim(editNome.Text) = '') or
     (Trim(editQuantidade.Text) = '') then
  begin
    ShowMessage('Preencha todos os campos!');
    Exit;
  end;

  codigo := Trim(editCodigo.Text);
  nome := Trim(editNome.Text);

  // Validar quantidade
  if not TryStrToInt(editQuantidade.Text, quantidade) then
  begin
    ShowMessage('A quantidade deve conter apenas números!');
    Exit;
  end;

  if quantidade <= 0 then
  begin
    ShowMessage('A quantidade deve ser maior que zero!');
    Exit;
  end;

  try
    // Preparar conexão
    SQLQuery1.Close;

    if not Transacao.Active then
      Transacao.StartTransaction;

    // Comando SQL
    SQLQuery1.SQL.Text :=
      'INSERT INTO produtos (codigo, nome, quantidade) ' +
      'VALUES (:codigo, :nome, :quantidade)';

    // Passar os valores
    SQLQuery1.ParamByName('codigo').AsString := codigo;
    SQLQuery1.ParamByName('nome').AsString := nome;
    SQLQuery1.ParamByName('quantidade').AsInteger := quantidade;

    // Executar cadastro
    SQLQuery1.ExecSQL;

    // Salvar no banco
    Transacao.Commit;

    // Mostrar na lista
    listarProdutos.Items.Add(
      'Código: ' + codigo +
      ' | Nome: ' + nome +
      ' | Quantidade: ' + IntToStr(quantidade)
    );

    ShowMessage('Produto cadastrado com sucesso!');

    // Limpar campos
    editCodigo.Clear;
    editNome.Clear;
    editQuantidade.Clear;

  except
    on E: Exception do
    begin
      if Transacao.Active then
        Transacao.Rollback;

      ShowMessage('Erro ao cadastrar: ' + E.Message);
    end;
  end;
end;


procedure TForm1.editCodigoChange(Sender: TObject);
begin

end;


{ EXCLUIR }


procedure TForm1.btnExcluirClick(Sender: TObject);
var
  codigo: string;
  selecionado: string;
  separador: integer;

begin
  if listarProdutos.ItemIndex = -1 then
  begin
    ShowMessage('Selecione um produto para excluir!');
    Exit;
  end;

  if MessageDlg(
    'Tem certeza que deseja excluir este produto?',
    mtConfirmation,
    [mbYes, mbNo],
    0
  ) <> mrYes then
    Exit;

  // Recuperar o código do produto selecionado
  selecionado := listarProdutos.Items[listarProdutos.ItemIndex];

    separador := Pos(' | ', selecionado);
  codigo := Copy(selecionado, Length('Código: ') + 1,
    separador - Length('Código: ') - 1);

  try
    SQLQuery1.Close;

    if not Transacao.Active then
      Transacao.StartTransaction;

    SQLQuery1.SQL.Text :=
      'DELETE FROM produtos WHERE codigo = :codigo';

    SQLQuery1.ParamByName('codigo').AsString := codigo;

    SQLQuery1.ExecSQL;

    Transacao.Commit;

    // Atualizar a lista com os dados do banco
    AtualizarLista;

    ShowMessage('Produto excluído com sucesso!');

  except
    on E: Exception do
    begin
      if Transacao.Active then
        Transacao.Rollback;

      ShowMessage('Erro ao excluir: ' + E.Message);
    end;
  end;
end;


procedure TForm1.InicializarBanco;
begin
  // Cria os componentes caso não existam no formulário
  if not Assigned(ConexaoSQLite) then
    ConexaoSQLite := TSQLite3Connection.Create(Self);
  if not Assigned(Transacao) then
    Transacao := TSQLTransaction.Create(Self);
  if not Assigned(SQLQuery1) then
    SQLQuery1 := TSQLQuery.Create(Self);

  // Liga um ao outro
  ConexaoSQLite.Transaction := Transacao;
  Transacao.DataBase := ConexaoSQLite;
  SQLQuery1.DataBase := ConexaoSQLite;
  SQLQuery1.Transaction := Transacao;

  // Banco na mesma pasta do executável
  ConexaoSQLite.DatabaseName :=
    ExtractFilePath(Application.ExeName) + 'estoque.db';
  ConexaoSQLite.Open;

  if not Transacao.Active then
    Transacao.StartTransaction;

  SQLQuery1.SQL.Text :=
    'CREATE TABLE IF NOT EXISTS produtos (' +
    'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
    'codigo TEXT NOT NULL UNIQUE, ' +
    'nome TEXT NOT NULL, ' +
    'quantidade INTEGER NOT NULL)';
  SQLQuery1.ExecSQL;

  Transacao.Commit;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  InicializarBanco;
  AtualizarLista;
end;




procedure TForm1.AtualizarLista;
begin
  listarProdutos.Items.Clear;

  SQLQuery1.Close;

  if not Transacao.Active then
    Transacao.StartTransaction;

  SQLQuery1.SQL.Text :=
    'SELECT codigo, nome, quantidade FROM produtos ORDER BY nome';

  SQLQuery1.Open;

  while not SQLQuery1.EOF do
  begin
    listarProdutos.Items.Add(
      'Código: ' + SQLQuery1.FieldByName('codigo').AsString +
      ' | Nome: ' + SQLQuery1.FieldByName('nome').AsString +
      ' | Quantidade: ' +
      SQLQuery1.FieldByName('quantidade').AsString
    );

    SQLQuery1.Next;
  end;

  SQLQuery1.Close;
  Transacao.Commit;
end;

end.
