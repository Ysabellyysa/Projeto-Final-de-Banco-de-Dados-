# Pré-processamento de Dados na prática: base Titanic 

Aplicação das tarefas de **limpeza**, **integração**, **redução** e **transformação** de dados
sobre a base pública Titanic, com a parte de banco de dados em **SQL (MySQL)** e o tratamento
estatístico em **Python (Google Colab)**.

> Projeto Final da disciplina de **Banco de Dados II**, Sistemas de Informação,
> Universidade Federal de Uberlândia (Campus Monte Carmelo).
> Marya Ysabella Colatino de Souza · Prof. Igor da Penha Natal.

---

## O que este projeto faz

1. Carrega os três arquivos da base Titanic (Kaggle) em tabelas do **MySQL**, convertendo campos vazios em `NULL`.
2. **Diagnostica** os problemas dos dados: valores ausentes, tarifas zero, homônimos, títulos embutidos no nome.
3. **Limpa** os dados em SQL: padroniza títulos (18 grafias → 5), trata tarifa zero e reduz a cabine ao deck.
4. **Integra** treino e teste e cria atributos de grupo com **funções de janela** (`COUNT(*) OVER (PARTITION BY ...)`).
5. **Reduz** atributos de pouco valor e entrega a visão final `passageiros_modelo`.
6. No **Python**, imputa ausentes, transforma, codifica, aplica PCA e mede o efeito de cada etapa
   com o mesmo classificador em quatro cenários.

## Estrutura

```
Projeto-Final-de-Banco-de-Dados-/
├── README.md
├── requirements.txt
├── data/
│   ├── train.csv                    891 passageiros com rótulo (Survived)
│   ├── test.csv                     418 passageiros sem rótulo
│   └── gender_submission.csv        exemplo de resposta do Kaggle (não é o rótulo real)
├── sql/                             PARTE 1: Banco de Dados (MySQL Workbench)
│   ├── 01_carga_sem_arquivo.sql     cria o banco e insere os dados (INSERT)
│   ├── 01_carga.sql                 alternativa com LOAD DATA (exige local_infile)
│   ├── 02_diagnostico.sql
│   ├── 03_limpeza.sql
│   ├── 04_integracao.sql
│   ├── 05_reducao.sql               cria a visão passageiros_modelo (saída do SQL)
│   └── 06_validacao.sql
├── 02_python_preprocessamento_colab.ipynb   PARTE 2: Python (Google Colab)
├── figures/                         figuras usadas no artigo
└── submissao.csv                    previsões para o arquivo de teste
```

## Como executar

### Parte 1: Banco de Dados (MySQL 8.0 + MySQL Workbench)

1. No Workbench, abra (**File → Open SQL Script**) e execute com o raio ⚡, **nesta ordem**:
   `01_carga_sem_arquivo.sql` → `02_diagnostico.sql` → `03_limpeza.sql` →
   `04_integracao.sql` → `05_reducao.sql` → `06_validacao.sql`.
2. Confira: o `01` termina com **891 / 418 / 418** linhas e o `06` mostra **OK** na coluna `resultado`.

### Ponte: exportar a visão final

O Colab roda nos servidores do Google e não acessa o MySQL local, então a saída da Parte 1 é exportada:

1. Em **Limit to 1000 rows**, escolha **Don't Limit** (a visão tem 1.309 linhas).
2. Execute `SELECT * FROM titanic.passageiros_modelo ORDER BY PassengerId;`
3. No *Result Grid*, clique em **Export** → formato **CSV** → salve como `passageiros_modelo.csv`.

### Parte 2: Python (Google Colab)

1. Em [colab.research.google.com](https://colab.research.google.com): **Arquivo → Fazer upload de notebook** →
   `02_python_preprocessamento_colab.ipynb`.
2. No ícone de pasta da barra lateral, envie `passageiros_modelo.csv`, `data/train.csv` e `data/gender_submission.csv`.
3. **Ambiente de execução → Executar tudo**. As figuras e o `submissao.csv` são gerados ao final.

| Etapa | Onde | O que sai |
|---|---|---|
| 01 Carga | MySQL | `raw_treino`, `raw_teste`, `raw_gender_submission` |
| 02 Diagnóstico | MySQL | só consultas |
| 03 Limpeza | MySQL | tabela `passageiros` |
| 04 Integração | MySQL | tabela `passageiros_integrados` |
| 05 Redução | MySQL | visão `passageiros_modelo` |
| 06 Validação | MySQL | conferência (OK) |
| Notebook | Colab | 27 atributos tratados, PCA, 4 cenários, 5 figuras, previsões |

## Resultados obtidos

Mesmo classificador (regressão logística) em quatro cenários, com validação cruzada estratificada
de 5 partes repetida 10 vezes (50 avaliações por cenário).

| Cenário | Atributos | AUC-ROC | Acurácia |
|---|---|---|---|
| A. Sem tratamento (descarta linhas com ausente) | 5 | 0,752 ± 0,030 | 0,698 ± 0,027 |
| B. Numéricas tratadas | 5 | 0,730 ± 0,026 | 0,706 ± 0,026 |
| C. + Categóricas codificadas | 10 | 0,853 ± 0,026 | 0,793 ± 0,028 |
| D. + Atributos criados no SQL | 27 | **0,867 ± 0,022** | **0,821 ± 0,026** |

Linha de base (responder sempre "não sobreviveu"): acurácia **0,616**.

O AUC do cenário A é maior que o do B porque o A é avaliado só nos 714 passageiros com idade.
Avaliado nas mesmas 714 linhas, o B tem AUC de 0,754, praticamente igual. Os passageiros sem idade
são, em maioria, da 3ª classe e sobreviveram menos (29,4% contra 40,6%).

## Notas de implementação

**Divisão entre SQL e Python.** O que é regra fixa, aplicada linha a linha ou entre tabelas
(padronizar títulos, unir arquivos, contar passageiros por bilhete), fica no SQL. O que depende de
estatísticas aprendidas nos dados (mediana, moda, média, desvio padrão) fica no Python, dentro de um
*pipeline* do scikit-learn, para ser calculado só com os dados de treino de cada partição.

**Por que unir treino e teste no SQL.** O mesmo bilhete aparece nos dois arquivos: 207 passageiros do
treino têm companheiros de viagem que só estão no teste. Sem a integração, o tamanho do grupo deles
sairia errado. O cálculo não usa o rótulo `Survived`, então não vaza a resposta.

**Por que o `gender_submission.csv` não é usado como rótulo.** Ele traz 1 para todas as mulheres e
0 para todos os homens: é um exemplo de resposta do Kaggle, não o resultado real do teste.

**Por que a carga usa INSERT.** O `LOAD DATA LOCAL INFILE` vem bloqueado por padrão no MySQL 8.0 e,
mesmo liberado, não encontrou os arquivos numa pasta do OneDrive com acento no caminho. O script
`01_carga_sem_arquivo.sql` foi gerado automaticamente a partir dos mesmos CSV, com os campos vazios
já convertidos em `NULL`. O `01_carga.sql`, com `LOAD DATA`, continua disponível como alternativa:
para usá-lo, adicione `OPT_LOCAL_INFILE=1` em *Edit Connection → Advanced → Others*, execute
`SET GLOBAL local_infile = 1;` e use um caminho sem acento.

## Tecnologias

MySQL Workbench · Python 3 · pandas · scikit-learn · Matplotlib · Google Colab

## Base de dados

Kaggle. *Titanic: Machine Learning from Disaster*. https://www.kaggle.com/competitions/titanic

## Licença

Trabalho acadêmico. Uso livre para fins educacionais.
