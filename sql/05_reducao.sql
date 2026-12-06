-- ETAPA 5 - REDUCAO DE ATRIBUTOS 
-- A visao passageiros_modelo e a saida da parte SQL, lida pelo Python
USE titanic;

CREATE OR REPLACE VIEW passageiros_modelo AS
SELECT PassengerId, origem, Survived,
       Pclass, Sex, Age, SibSp, Parch, Fare, Embarked,
       titulo, deck, tem_cabine, tamanho_familia, tamanho_grupo, tarifa_por_pessoa
FROM passageiros_integrados;

SELECT COUNT(DISTINCT Name)   AS nomes_distintos,
       COUNT(DISTINCT Ticket) AS bilhetes_distintos,
       COUNT(DISTINCT Cabin)  AS cabines_distintas,
       COUNT(*)               AS passageiros
FROM (SELECT Name, Ticket, Cabin FROM raw_treino
      UNION ALL SELECT Name, Ticket, Cabin FROM raw_teste) AS todos;
