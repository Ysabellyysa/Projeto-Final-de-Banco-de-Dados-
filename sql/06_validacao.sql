-- ETAPA 6 - VALIDACAO 
-- Confere se a integracao nao perdeu nem duplicou passageiros.

USE titanic;

SELECT
    (SELECT COUNT(*) FROM raw_treino) + (SELECT COUNT(*) FROM raw_teste) AS linhas_origem,
    COUNT(*)                                        AS linhas_modelo,
    COUNT(DISTINCT PassengerId)                     AS ids_distintos,
    SUM(origem = 'treino' AND Survived IS NULL)     AS treino_sem_rotulo,
    SUM(origem = 'teste'  AND Survived IS NOT NULL) AS teste_com_rotulo,
    CASE WHEN COUNT(*) = (SELECT COUNT(*) FROM raw_treino) + (SELECT COUNT(*) FROM raw_teste)
          AND COUNT(*) = COUNT(DISTINCT PassengerId)
          AND SUM(origem = 'treino' AND Survived IS NULL) = 0
          AND SUM(origem = 'teste'  AND Survived IS NOT NULL) = 0
         THEN 'OK' ELSE 'ERRO' END                  AS resultado
FROM passageiros_modelo;

-- Ausentes que sobram para o Python tratar
SELECT origem,
       SUM(Age IS NULL)               AS Age,
       SUM(Fare IS NULL)              AS Fare,
       SUM(tarifa_por_pessoa IS NULL) AS tarifa_por_pessoa,
       SUM(Embarked IS NULL)          AS Embarked
FROM passageiros_modelo
GROUP BY origem;

SELECT * FROM passageiros_modelo ORDER BY PassengerId LIMIT 10;
