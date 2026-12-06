
-- ETAPA 2 - DIAGNOSTICO 
-- Apenas consultas: mede os problemas antes de tratar
USE titanic;

-- valores ausentes e tarifas zero por arquivo
SELECT 'treino' AS origem, COUNT(*) AS linhas,
       SUM(Age IS NULL)      AS Age_nulos,
       SUM(Cabin IS NULL)    AS Cabin_nulos,
       SUM(Embarked IS NULL) AS Embarked_nulos,
       SUM(Fare IS NULL)     AS Fare_nulos,
       SUM(Fare = 0)         AS Fare_zero
FROM raw_treino
UNION ALL
SELECT 'teste', COUNT(*),
       SUM(Age IS NULL), SUM(Cabin IS NULL), SUM(Embarked IS NULL),
       SUM(Fare IS NULL), SUM(Fare = 0)
FROM raw_teste;

-- distribuicao do rotulo 
SELECT Survived, COUNT(*) AS passageiros,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM raw_treino), 2) AS pct
FROM raw_treino
GROUP BY Survived;

-- sobrevivencia por sexo e classe
SELECT Sex, Pclass, COUNT(*) AS passageiros,
       ROUND(100.0 * AVG(Survived), 1) AS pct_sobreviventes
FROM raw_treino
GROUP BY Sex, Pclass
ORDER BY Sex, Pclass;

-- dplicatas: nomes repetidos entre treino e teste
SELECT t.*
FROM (SELECT PassengerId, Name, Age, Ticket, 'treino' AS origem FROM raw_treino
      UNION ALL
      SELECT PassengerId, Name, Age, Ticket, 'teste' FROM raw_teste) AS t
WHERE t.Name IN (SELECT Name FROM (SELECT Name FROM raw_treino
                                   UNION ALL SELECT Name FROM raw_teste) AS n
                 GROUP BY Name HAVING COUNT(*) > 1)
ORDER BY t.Name, t.PassengerId;
-- Resultado: idades e bilhetes diferentes 

SELECT COUNT(*)                   AS bilhetes_compartilhados,
       SUM(tarifas_distintas = 1) AS com_tarifa_unica,
       MAX(passageiros)           AS maior_grupo
FROM (SELECT Ticket, COUNT(*) AS passageiros, COUNT(DISTINCT Fare) AS tarifas_distintas
      FROM (SELECT Ticket, Fare FROM raw_treino
            UNION ALL SELECT Ticket, Fare FROM raw_teste) AS todos
      GROUP BY Ticket
      HAVING COUNT(*) > 1) AS g;

-- titulos de tratamento escondidos no nome
SELECT TRIM(SUBSTRING(Name, INSTR(Name, ',') + 1,
                      INSTR(Name, '.') - INSTR(Name, ',') - 1)) AS titulo,
       COUNT(*) AS passageiros
FROM (SELECT Name FROM raw_treino UNION ALL SELECT Name FROM raw_teste) AS todos
GROUP BY titulo
ORDER BY passageiros DESC;

SELECT t.Sex, g.Survived AS previsao, COUNT(*) AS passageiros
FROM raw_teste t
JOIN raw_gender_submission g ON g.PassengerId = t.PassengerId
GROUP BY t.Sex, g.Survived;

