--Sql contendo todos os testes no bd

--INSERT Cadastrar um hóspede
BEGIN;

INSERT INTO "Hospede" (nome_completo, documento, data_nascimento, email, telefone, cidade, estado)
VALUES ('Helena Prado Teste', '111.222.333-44', '1990-05-10', 'helena.prado@exemplo.com', '34990001111', 'Uberlandia', 'MG');

SELECT id_hospede, nome_completo, documento, pais, status FROM "Hospede" WHERE documento = '111.222.333-44';

ROLLBACK;

SELECT COUNT(*) AS helena_existe FROM "Hospede" WHERE documento = '111.222.333-44';   


--Criar uma reserva com unidade e sinal de 20%

BEGIN;

INSERT INTO "Reserva" (id_hospede, data_entrada, data_saida, quantidade_adultos, quantidade_criancas, status)
VALUES ((SELECT id_hospede FROM "Hospede" WHERE documento = '981.933.190-01'), '2026-12-10', '2026-12-13', 2, 0, 'Pendente');

INSERT INTO "Reserva_Unidade" (id_reserva, id_unidade, data_entrada, data_saida, preco_dia)
VALUES ((SELECT MAX(id_reserva) FROM "Reserva"),
        (SELECT id_unidade FROM "Unidade" WHERE numero = 'C02'),
        '2026-12-10', '2026-12-13',
        (SELECT diaria_fixa FROM "Categoria_Unidade" WHERE nome = 'Chalé'));

INSERT INTO "Pagamento" (id_reserva, id_forma, tipo, valor, status)
VALUES ((SELECT MAX(id_reserva) FROM "Reserva"),
        (SELECT id_forma FROM "Forma_pagamento" WHERE nome = 'PIX'),
        'Sinal', 270.00, 'Aprovado');

SELECT r.id_reserva, r.status, ru.preco_dia, ru.data_saida - ru.data_entrada AS diarias, p.valor AS sinal
FROM "Reserva" r
JOIN "Reserva_Unidade" ru ON ru.id_reserva = r.id_reserva
JOIN "Pagamento" p        ON p.id_reserva = r.id_reserva
WHERE r.id_reserva = (SELECT MAX(id_reserva) FROM "Reserva");

ROLLBACK;

SELECT COUNT(*) AS reservas FROM "Reserva";   




-- Aprovar o sinal e confirmar a reserva 46

BEGIN;

UPDATE "Pagamento" SET status = 'Aprovado'   WHERE id_pagamento = 83;
UPDATE "Reserva"   SET status = 'Confirmada' WHERE id_reserva = 46;

SELECT r.id_reserva, r.status AS reserva, p.status AS sinal, p.valor
FROM "Reserva" r JOIN "Pagamento" p ON p.id_reserva = r.id_reserva
WHERE r.id_reserva = 46;

ROLLBACK;

SELECT status FROM "Reserva" WHERE id_reserva = 46;   


--Reajustar o preço do Jantar sem mudar consumos antigos

BEGIN;

UPDATE "Servico" SET preco_unitario = 50.00 WHERE nome = 'Jantar';

SELECT s.preco_unitario AS preco_catalogo, c.preco_unitario AS preco_cobrado, COUNT(*) AS lancamentos
FROM "Servico" s JOIN "Consumo" c ON c.id_servico = s.id_servico
WHERE s.nome = 'Jantar'
GROUP BY s.preco_unitario, c.preco_unitario;

ROLLBACK;

SELECT preco_unitario FROM "Servico" WHERE nome = 'Jantar';  
-- resultado : 45 -> com o rollback


-- Cancelar a reserva 39 e devolver o sinal (estorno)

BEGIN;

UPDATE "Reserva" SET status = 'Cancelada' WHERE id_reserva = 39;

INSERT INTO "Pagamento" (id_reserva, id_forma, tipo, valor, status)
VALUES (39, 1, 'Estorno', 250.00, 'Aprovado');

SELECT r.status AS reserva, COUNT(*) AS pagamentos,
       SUM(CASE WHEN p.tipo = 'Estorno' THEN -p.valor ELSE p.valor END) AS recebido_liquido
FROM "Reserva" r JOIN "Pagamento" p ON p.id_reserva = r.id_reserva
WHERE r.id_reserva = 39
GROUP BY r.status;

ROLLBACK;

SELECT status FROM "Reserva" WHERE id_reserva = 39;   

-- Apagar um consumo lançado por engano (reserva 44)

BEGIN;

SELECT COUNT(*) AS antes FROM "Consumo" WHERE id_reserva = 44;
DELETE FROM "Consumo" WHERE id_reserva = 44;
SELECT COUNT(*) AS depois FROM "Consumo" WHERE id_reserva = 44;

ROLLBACK;

SELECT COUNT(*) AS apos_rollback FROM "Consumo" WHERE id_reserva = 44;   


-- Apagar o cadastro de um hóspede que nunca reservou

BEGIN;

DELETE FROM "Hospede" WHERE documento = '981.933.190-01';

SELECT COUNT(*) AS hospedes FROM "Hospede";

ROLLBACK;

SELECT COUNT(*) AS hospedes FROM "Hospede";   


--**Nessa Parte testaremos as regras do BD, então todos os testes devem direcionar para ERRO;**

-- Reserva para um hóspede que não existe
-- ERRO "violates foreign key constraint".
INSERT INTO "Reserva" (id_hospede, data_entrada, data_saida) VALUES (999999, '2027-03-01', '2027-03-03');

-- Apagar um hóspede que já tem reservas
-- ERRO "violates foreign key constraint".
DELETE FROM "Hospede" WHERE documento = '986.987.973-00';

-- Pagamento com forma de pagamento que não existe
-- ERRO "violates foreign key constraint".
INSERT INTO "Pagamento" (id_reserva, id_forma, tipo, valor, status) VALUES (1, 999999, 'Sinal', 10, 'Pendente');

-- Apagar uma unidade que já foi reservada
-- ERRO "violates foreign key constraint".
DELETE FROM "Unidade" WHERE numero = '101';

-- Hóspede com documento repetido
-- ERRO "duplicate key value violates unique constraint".
INSERT INTO "Hospede" (nome_completo, documento, data_nascimento) VALUES ('Repetido', '986.987.973-00', '1990-01-01');

-- Unidade com número repetido
-- ERRO "duplicate key value violates unique constraint".
INSERT INTO "Unidade" (id_categoria, numero) VALUES (1, '101');

-- Mesma unidade duas vezes na mesma reserva
-- ERRO "duplicate key value violates unique constraint". 
INSERT INTO "Reserva_Unidade" (id_reserva, id_unidade, data_entrada, data_saida, preco_dia)
VALUES (1, 1, '2027-03-01', '2027-03-03', 180);

-- Reserva sem hóspede titular
INSERT INTO "Reserva" (id_hospede, data_entrada, data_saida) VALUES (NULL, '2027-03-01', '2027-03-03');
--ERRO null value in column id_hospede violates not-null constraint.

--Data de saída igual à de entrada

BEGIN;
INSERT INTO "Reserva_Unidade" (id_reserva, id_unidade, data_entrada, data_saida, preco_dia)
VALUES (1, 11, '2027-05-10', '2027-05-10', 250);
SELECT 'ACEITO: regra RN08 não está no banco' AS resultado;
ROLLBACK;

-- Pagamento com valor negativo

-- ---------------------------------------------------------------------
BEGIN;
INSERT INTO "Pagamento" (id_reserva, id_forma, tipo, valor, status) VALUES (1, 1, 'Sinal', -50, 'Aprovado');
SELECT 'negado' AS resultado;
ROLLBACK;

--Consumo com quantidade zero
BEGIN;
INSERT INTO "Consumo" (id_reserva, id_servico, quantidade, preco_unitario) VALUES (1, 1, 0, 45);
SELECT 'negado' AS resultado;
ROLLBACK;

-- Um hóspede sai e outro entra no MESMO dia (Aqui é uma correção do problema que o professor citou na lógica )

BEGIN;
INSERT INTO "Reserva_Unidade" (id_reserva, id_unidade, data_entrada, data_saida, preco_dia)
VALUES (47, 1, '2026-11-30', '2026-12-02', 180);
SELECT 'ACEITO: troca no mesmo dia é permitida' AS resultado;
ROLLBACK;

-- Algum titular era menor de 18 anos na data da reserva?
-- 0 linhas.
SELECT r.id_reserva, h.nome_completo, h.data_nascimento, r.data_reserva
FROM "Reserva" r
JOIN "Hospede" h ON h.id_hospede = r.id_hospede
WHERE h.data_nascimento > r.data_reserva::date - INTERVAL '18 years';

Há duas reservas ativas na mesma unidade com datas que se cruzam?

SELECT a.id_unidade, a.id_reserva AS reserva_a, b.id_reserva AS reserva_b
FROM "Reserva_Unidade" a
JOIN "Reserva_Unidade" b 
ON b.id_unidade = a.id_unidade
                        AND b.id_reserva_unidade > a.id_reserva_unidade
                        AND a.data_entrada < b.data_saida
                        AND b.data_entrada < a.data_saida
JOIN "Reserva" ra ON ra.id_reserva = a.id_reserva
JOIN "Reserva" rb ON rb.id_reserva = b.id_reserva
WHERE ra.status <> 'Cancelada' AND rb.status <> 'Cancelada';
-- Aparece 0 linhas
