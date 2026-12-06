-- ETAPA 4 - INTEGRACAO 
-- Atributos de grupo calculados com funcoes de janela, sobre treino + teste

USE titanic;

DROP TABLE IF EXISTS passageiros_integrados;
CREATE TABLE passageiros_integrados AS
SELECT
    p.*,
    p.SibSp + p.Parch + 1                                    AS tamanho_familia,
    COUNT(*) OVER (PARTITION BY p.Ticket)                    AS tamanho_grupo,
    ROUND(p.Fare / COUNT(*) OVER (PARTITION BY p.Ticket), 4) AS tarifa_por_pessoa
FROM passageiros p;

ALTER TABLE passageiros_integrados ADD PRIMARY KEY (PassengerId);

-- Quantos passageiros ha em cada tamanho de grupo e em qual arquivo
SELECT tamanho_grupo, COUNT(*) AS passageiros,
       SUM(origem = 'treino') AS no_treino,
       SUM(origem = 'teste')  AS no_teste
FROM passageiros_integrados
GROUP BY tamanho_grupo
ORDER BY tamanho_grupo;

-- Passageiros do treino com companheiros de bilhete que so estao no teste
SELECT COUNT(*) AS passageiros_treino_afetados
FROM passageiros_integrados t
WHERE t.origem = 'treino'
  AND EXISTS (SELECT 1 FROM passageiros_integrados x
              WHERE x.Ticket = t.Ticket AND x.origem = 'teste');
