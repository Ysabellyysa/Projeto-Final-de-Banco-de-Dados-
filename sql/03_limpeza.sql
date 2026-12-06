-- ETAPA 3 - LIMPEZA
-- Une treino e teste na tabela passageiros e aplica as regras de limpeza
--   1. titulo extraido do nome e padronizado 
--   2. tarifa zero 
--   3. cabine 
--   4. TRIM nos campos de texto
-- Idade e porto ausentes nao sao preenchidos aqui como a mediana e a moda
-- precisam ser calculadas so com o treino, dentro do Python.
USE titanic;

DROP TABLE IF EXISTS passageiros;
CREATE TABLE passageiros AS
SELECT
    PassengerId,
    Survived,
    Pclass,
    TRIM(Name)                                  AS Name,
    TRIM(Sex)                                   AS Sex,
    Age,
    SibSp,
    Parch,
    TRIM(Ticket)                                AS Ticket,
    CASE WHEN Fare = 0 THEN NULL ELSE Fare END  AS Fare,
    Embarked,
    CASE
        WHEN titulo_original IN ('Mr', 'Mrs', 'Miss', 'Master') THEN titulo_original
        WHEN titulo_original IN ('Mlle', 'Ms')                  THEN 'Miss'
        WHEN titulo_original = 'Mme'                            THEN 'Mrs'
        ELSE 'Raro'
    END                                         AS titulo,
    CASE WHEN Cabin IS NULL THEN 'U'
         ELSE SUBSTRING(TRIM(Cabin), 1, 1) END  AS deck,
    CASE WHEN Cabin IS NULL THEN 0 ELSE 1 END   AS tem_cabine,
    origem
FROM (
    SELECT u.*,
           TRIM(SUBSTRING(u.Name, INSTR(u.Name, ',') + 1,
                          INSTR(u.Name, '.') - INSTR(u.Name, ',') - 1)) AS titulo_original
    FROM (
        SELECT PassengerId, Survived, Pclass, Name, Sex, Age, SibSp, Parch,
               Ticket, Fare, Cabin, Embarked, 'treino' AS origem
        FROM raw_treino
        UNION ALL
        SELECT PassengerId, NULL, Pclass, Name, Sex, Age, SibSp, Parch,
               Ticket, Fare, Cabin, Embarked, 'teste'
        FROM raw_teste
    ) AS u
) AS com_titulo;

ALTER TABLE passageiros ADD PRIMARY KEY (PassengerId);

SELECT titulo, COUNT(*) AS passageiros
FROM passageiros
GROUP BY titulo
ORDER BY passageiros DESC;
