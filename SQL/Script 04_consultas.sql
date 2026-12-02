

-- Quais hóspedes adultos, ativos e com e-mail são de MG ou estrangeiros?

SELECT id_hospede, nome_completo, documento, cidade, estado, pais, email
FROM "Hospede"
WHERE status = 'Ativo'
  AND email IS NOT NULL
  AND data_nascimento <= DATE '2026-11-29' - INTERVAL '18 years'
  AND (estado = 'MG' OR pais <> 'Brasil')
ORDER BY pais, estado, nome_completo;
-- Resultado: 14 linhas (9 de MG, 5 de Argentina/Itália/Uruguai).

-- Quais reservas de dez/2026 a jan/2027, confirmadas ou pendentes, têm 4+ pessoas?

SELECT id_reserva, id_hospede, data_entrada, data_saida, status,
       quantidade_adultos + quantidade_criancas AS pessoas
FROM "Reserva"
WHERE status IN ('Confirmada', 'Pendente')
  AND data_entrada BETWEEN DATE '2026-12-01' AND DATE '2027-01-31'
  AND quantidade_adultos + quantidade_criancas >= 4
ORDER BY data_entrada, id_reserva;
-- Resultado: 7 reservas (5 Confirmadas, 2 Pendentes). a maior é a 6, com 7 pessoas.

-- Quais unidades não estão prontas hoje (limpeza, manutenção ou inativa)?

SELECT numero, andar, status, descricao
FROM "Unidade"
WHERE status NOT IN ('Disponível', 'Ocupada')
ORDER BY status, numero;
-- Resultado: 3 unidades: 104 Em limpeza, 205 Em manutenção, 108 Inativa.

-- Quem está hospedado agora, em qual unidade e até quando? (5 tabelas)


SELECT r.id_reserva, h.nome_completo AS titular, u.numero AS unidade, cu.nome AS categoria,
       ru.data_saida, ru.data_saida - ru.data_entrada AS noites
FROM "Reserva" r
JOIN "Hospede" h             ON h.id_hospede = r.id_hospede
JOIN "Reserva_Unidade" ru    ON ru.id_reserva = r.id_reserva
JOIN "Unidade" u             ON u.id_unidade = ru.id_unidade
JOIN "Categoria_Unidade" cu  ON cu.id_categoria = u.id_categoria
WHERE r.status = 'Em hospedagem'
ORDER BY ru.data_saida, u.numero;
-- Resultado: 4 linhas: reservas 40, 41, 44 (Básico) e 43 (chalé C01), igual às unidades "Ocupada".

-- Quais adultos ativos se cadastraram e nunca reservaram? (LEFT JOIN)

SELECT h.id_hospede, h.nome_completo, h.cidade, h.estado, h.data_cadastro::date AS cadastro
FROM "Hospede" h
LEFT JOIN "Reserva" r ON r.id_hospede = h.id_hospede
WHERE r.id_reserva IS NULL
  AND h.status = 'Ativo'
  AND h.data_nascimento <= DATE '2026-11-29' - INTERVAL '18 years'
ORDER BY h.data_cadastro DESC
LIMIT 10;
-- Resultado: 10 linhas. o mais recente é Heitor Fernandes Barbosa (29/11/2026).


-- O que foi lançado na conta da reserva 13 e onde? 

SELECT c.data_consumo, s.nome AS servico, COALESCE(u.numero, 'Reserva toda') AS unidade,
       c.quantidade, c.preco_unitario, c.quantidade * c.preco_unitario AS subtotal
FROM "Consumo" c
JOIN "Servico" s               ON s.id_servico = c.id_servico
LEFT JOIN "Reserva_Unidade" ru ON ru.id_reserva_unidade = c.id_reserva_unidade
LEFT JOIN "Unidade" u          ON u.id_unidade = ru.id_unidade
WHERE c.id_reserva = 13
ORDER BY c.data_consumo;
-- Resultado: 7 lançamentos, total R$ 469,00.

--AGREGAÇÃO | GROUP BY |HAVING

-- Quanto entrou por forma de pagamento?


SELECT f.nome AS forma, COUNT(*) AS qtd, SUM(p.valor) AS total, ROUND(AVG(p.valor), 2) AS ticket_medio
FROM "Pagamento" p
JOIN "Forma_pagamento" f ON f.id_forma = p.id_forma
WHERE p.status = 'Aprovado' AND p.tipo <> 'Estorno'
GROUP BY f.nome
ORDER BY total DESC;
-- Resultado: PIX 47 (R$ 25.822,00); crédito 15 (10.368,00); débito 7 (9.057,50); transferência 6 (3.706,00). Sem dinheiro.

-- Quais serviços rendem pelo menos R$ 300? (pergunta gerencial 4)
-- Resultado: Jantar 4.860,00 | Transporte 1.050,00 | Passeio 1.000,00 | Estacionamento 605,00.
SELECT s.nome AS servico, SUM(c.quantidade) AS unidades, SUM(c.quantidade * c.preco_unitario) AS receita
FROM "Consumo" c
JOIN "Servico" s ON s.id_servico = c.id_servico
GROUP BY s.nome
HAVING SUM(c.quantidade * c.preco_unitario) >= 300
ORDER BY receita DESC
LIMIT 5;

-- Quais categorias mais venderam diárias no último ano? (pergunta gerencial 3)
-- Resultado: Básico 88 diárias (16.290,00) | Superior 58 (14.937,50) | Chalé 12 (5.400,00) | Suíte Família 3 (1.200,00).
SELECT cu.nome AS categoria,
       COUNT(DISTINCT ru.id_reserva)                      AS reservas,
       SUM(ru.data_saida - ru.data_entrada)               AS diarias,
       SUM(ru.preco_dia * (ru.data_saida - ru.data_entrada)) AS receita
FROM "Reserva_Unidade" ru
JOIN "Reserva" r            ON r.id_reserva = ru.id_reserva
JOIN "Unidade" u            ON u.id_unidade = ru.id_unidade
JOIN "Categoria_Unidade" cu ON cu.id_categoria = u.id_categoria
WHERE r.status <> 'Cancelada'
  AND ru.data_entrada BETWEEN DATE '2026-11-29' - INTERVAL '1 year' AND DATE '2026-11-29'
GROUP BY cu.nome
ORDER BY diarias DESC;


--SUBCONSULTAS
-- Quais serviços ativos custam mais que a média do catálogo? (subconsulta ESCALAR)

-- Resultado: média R$ 24,30; acima dela: Transporte 75, Jantar 45, Passeio 40, Cama Extra 25.
SELECT nome, forma_pag, preco_unitario
FROM "Servico"
WHERE status = 'Ativo'
  AND preco_unitario > (SELECT AVG(preco_unitario) FROM "Servico" WHERE status = 'Ativo')
ORDER BY preco_unitario DESC;

-- Quais hóspedes tiveram pagamento recusado? (subconsulta com IN)
-- Resultado: 4 hóspedes: Beatriz Oliveira Cavalcanti, Cecilia Pinto Almeida, Clara Barbosa Gomes, Priscila Teixeira Araujo.
SELECT id_hospede, nome_completo, telefone, email
FROM "Hospede"
WHERE id_hospede IN (SELECT r.id_hospede
                     FROM "Reserva" r
                     JOIN "Pagamento" p ON p.id_reserva = r.id_reserva
                     WHERE p.status = 'Recusado')
ORDER BY nome_completo;


-- Receita mensal: diárias x serviços x recebido (pergunta gerencial 2)
-- Tabelas: Reserva_Unidade, Reserva, Consumo, Pagamento | Doc: seção 7 (pergunta 2): diárias no mês em que
--          acontecem; serviços pela data do consumo; Pagamento = caixa real (estorno entra negativo, seção 5.1)
-- Resultado: nov/2026 = diárias 6.920,00 | serviços 1.218,00 | recebido 4.744,00; dez/2026 = diárias 15.120,00 (já reservadas).
WITH RECURSIVE meses (mes_ini, mes_fim) AS (
    SELECT DATE '2026-01-01', DATE '2026-02-01'
    UNION ALL
    SELECT mes_fim, (mes_fim + INTERVAL '1 month')::date FROM meses WHERE mes_fim < DATE '2027-01-01'
),
diarias AS (
    SELECT m.mes_ini,
           SUM(ru.preco_dia * (LEAST(ru.data_saida, m.mes_fim) - GREATEST(ru.data_entrada, m.mes_ini))) AS valor
    FROM meses m
    JOIN "Reserva_Unidade" ru ON ru.data_entrada < m.mes_fim AND ru.data_saida > m.mes_ini
    JOIN "Reserva" r          ON r.id_reserva = ru.id_reserva AND r.status <> 'Cancelada'
    GROUP BY m.mes_ini
),
servicos AS (
    SELECT DATE_TRUNC('month', data_consumo)::date AS mes_ini, SUM(quantidade * preco_unitario) AS valor
    FROM "Consumo" GROUP BY 1
),
recebido AS (
    SELECT DATE_TRUNC('month', data_pagamento)::date AS mes_ini,
           SUM(CASE WHEN tipo = 'Estorno' THEN -valor ELSE valor END) AS valor
    FROM "Pagamento" WHERE status = 'Aprovado' GROUP BY 1
)
SELECT TO_CHAR(m.mes_ini, 'YYYY-MM') AS mes,
       COALESCE(d.valor, 0) AS receita_diarias,
       COALESCE(s.valor, 0) AS receita_servicos,
       COALESCE(p.valor, 0) AS recebido_liquido
FROM meses m
LEFT JOIN diarias  d ON d.mes_ini = m.mes_ini
LEFT JOIN servicos s ON s.mes_ini = m.mes_ini
LEFT JOIN recebido p ON p.mes_ini = m.mes_ini
ORDER BY m.mes_ini;

-- Top 10 hóspedes: reservas e valor gasto (pergunta gerencial 5)
-- Resultado: 1º Priscila Teixeira Araujo (4 reservas, R$ 6.722,00); 2º Marina Teixeira Alves (3, 3.918,00); 3º Davi Teixeira Cavalcanti (3, 3.672,00).
WITH diarias AS (
    SELECT id_reserva, SUM(preco_dia * (data_saida - data_entrada)) AS valor
    FROM "Reserva_Unidade" GROUP BY id_reserva
),
servicos AS (
    SELECT id_reserva, SUM(quantidade * preco_unitario) AS valor
    FROM "Consumo" GROUP BY id_reserva
)
SELECT h.nome_completo,
       COUNT(*)                                              AS reservas,
       SUM(COALESCE(d.valor, 0) + COALESCE(s.valor, 0))      AS total_gasto
FROM "Hospede" h
JOIN "Reserva" r     ON r.id_hospede = h.id_hospede AND r.status <> 'Cancelada'
LEFT JOIN diarias d  ON d.id_reserva = r.id_reserva
LEFT JOIN servicos s ON s.id_reserva = r.id_reserva
GROUP BY h.id_hospede, h.nome_completo
ORDER BY reservas DESC, total_gasto DESC, h.nome_completo
LIMIT 10;

-- Quais unidades estão reservadas em determinado período? (período: 20/12/2026 a 05/01/2027)
-- Resultado: 10 linhas, 7 unidades: 103, 106, 107, 204, 206, 304 (2 reservas), C01 (2 reservas) e C02.
SELECT u.numero AS unidade, cu.nome AS categoria, r.id_reserva, h.nome_completo AS titular,
       r.status, ru.data_entrada, ru.data_saida
FROM "Reserva_Unidade" ru
JOIN "Reserva" r            ON r.id_reserva = ru.id_reserva
JOIN "Unidade" u            ON u.id_unidade = ru.id_unidade
JOIN "Categoria_Unidade" cu ON cu.id_categoria = u.id_categoria
JOIN "Hospede" h            ON h.id_hospede = r.id_hospede
WHERE r.status <> 'Cancelada'
  AND ru.data_entrada < DATE '2027-01-05'     -- fim do período
  AND ru.data_saida   > DATE '2026-12-20'     -- início do período
ORDER BY u.numero, ru.data_entrada;

--Qual é o faturamento por mês? (dinheiro que realmente entrou, já descontados os estornos)
-- Resultado: fev R$ 1.990,00 | mar 3.526,00 | abr 3.710,00 | mai 6.184,00 | jun 4.678,00 | jul 6.176,50 |ago 6.614,00 | set 5.986,00 (estorno 180) | out 4.765,00 (estorno 220) | nov 4.744,00 (estorno 180).
SELECT TO_CHAR(data_pagamento, 'YYYY-MM')                                   AS mes,
       COUNT(*)                                                             AS pagamentos,
       SUM(valor) FILTER (WHERE tipo <> 'Estorno')                          AS entradas,
       COALESCE(SUM(valor) FILTER (WHERE tipo = 'Estorno'), 0)              AS estornos,
       SUM(CASE WHEN tipo = 'Estorno' THEN -valor ELSE valor END)           AS faturamento_liquido
FROM "Pagamento"
WHERE status = 'Aprovado'
GROUP BY 1
ORDER BY 1;

-- Quais hóspedes utilizaram mais serviços?
-- Resultado: 1 Priscila Teixeira Araujo12 lançamentos, 45 itens, 7 serviços, R$ 1.052,00 . 2Rodrigo Dias Alves (12, 24, 5, R$ 1.004,00); 3º Marina Teixeira Alves (10, 25, 5, R$ 718,00).
SELECT h.nome_completo,
       COUNT(*)                          AS lancamentos,
       SUM(c.quantidade)                 AS itens,
       COUNT(DISTINCT c.id_servico)      AS servicos_diferentes,
       SUM(c.quantidade * c.preco_unitario) AS total_gasto
FROM "Hospede" h
JOIN "Reserva" r ON r.id_hospede = h.id_hospede
JOIN "Consumo" c ON c.id_reserva = r.id_reserva
GROUP BY h.id_hospede, h.nome_completo
ORDER BY lancamentos DESC, total_gasto DESC, h.nome_completo
LIMIT 10;
