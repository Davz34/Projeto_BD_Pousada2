### 1. Como identificar quais unidades foram mais reservadas em um determinado período?

Para listar as 5 unidades mais reservadas em um intervalo específico (por exemplo, durante o ano de **2026**), cruzamos as tabelas `Unidade`, `Categoria_Unidade`, `Reserva_Unidade` e `Reserva`.

#### Resposta / Lógica Aplicada

* **Filtro de status válidos:** Consideramos apenas reservas com status `'Confirmada'`, `'Em hospedagem'` ou `'Finalizada'`, desconsiderando reservas canceladas, pendentes ou com *no-show* (`'Não compareceu'`).
* **Recorte exato de diárias (`LEAST` e `GREATEST`):** Como algumas reservas iniciam no fim de 2026 e terminam em janeiro de 2027, o cálculo delimita as datas dentro da janela consultada (`2026-01-01` a `2026-12-31`) para não distorcer o total de diárias nem a receita do período.
* **Ordenação e limite (`ORDER BY` + `LIMIT 5`):** Ordenamos pela maior quantidade de reservas, usando o total de diárias como critério de desempate, exibindo o Top 5 da pousada.

#### Consulta SQL

```sql
SELECT 
    u.numero AS unidade,
    c.nome AS categoria,
    COUNT(ru.id_reserva_unidade) AS total_reservas,
    SUM(LEAST(ru.data_saida, DATE '2026-12-31') - GREATEST(ru.data_entrada, DATE '2026-01-01')) AS total_diarias_no_periodo,
    SUM((LEAST(ru.data_saida, DATE '2026-12-31') - GREATEST(ru.data_entrada, DATE '2026-01-01')) * ru.preco_dia) AS receita_gerada_no_periodo
FROM "Unidade" u
JOIN "Categoria_Unidade" c ON c.id_categoria = u.id_categoria
LEFT JOIN "Reserva_Unidade" ru ON ru.id_unidade = u.id_unidade
    AND ru.data_entrada < DATE '2026-12-31'
    AND ru.data_saida > DATE '2026-01-01'
LEFT JOIN "Reserva" r ON r.id_reserva = ru.id_reserva
    AND r.status IN ('Confirmada', 'Em hospedagem', 'Finalizada')
GROUP BY u.id_unidade, u.numero, c.nome
ORDER BY total_reservas DESC, total_diarias_no_periodo DESC, u.numero ASC
LIMIT 5;
```

#### Resultado Obtido

| unidade | categoria | total_reservas | total_diarias_no_periodo | receita_gerada_no_periodo |
| :---: | :---: | :---: | :---: | :---: |
| 101 | Basico | 7 | 30 | 5490.00 |
| 105 | Basico | 5 | 22 | 4185.00 |
| C01 | Chalé | 4 | 23 | 11587.50 |
| 205 | Superior | 4 | 21 | 5250.00 |
| 102 | Basico | 4 | 19 | 3420.00 |

---

### 2. Como impedir que dois hóspedes reservem datas sobrepostas?

Para evitar que dois hóspedes reservem a mesma unidade em períodos conflitantes, executamos uma consulta de verificação de disponibilidade antes de registrar o vínculo na tabela `Reserva_Unidade`.

#### Resposta / Lógica Aplicada

* **Regra matemática de sobreposição:** Dois intervalos de datas se sobrepõem quando a entrada já cadastrada é anterior à nova saída (`ru.data_entrada < nova_saida`) **e** a saída já cadastrada é posterior à nova entrada (`ru.data_saida > nova_entrada`). O uso de `<` e `>` estritos permite o *check-out* de um hóspede no mesmo dia do *check-in* de outro.
* **Desconsideração de reservas inativas:** Reservas com status `'Cancelada'` ou `'Não compareceu'` são ignoradas pelo filtro, pois não bloqueiam a unidade.
* **Comportamento esperado:**
  * **Se estiver liberado:** A consulta retornará **0 linhas**, autorizando a inclusão da reserva.
  * **Se houver conflito:** A consulta retornará os dados da reserva existente no período, bloqueando a nova solicitação.

#### Consulta SQL

```sql
SELECT 
    ru.id_reserva_unidade,
    r.id_reserva,
    u.numero AS unidade,
    ru.data_entrada,
    ru.data_saida,
    r.status
FROM "Reserva_Unidade" ru
JOIN "Reserva" r ON r.id_reserva = ru.id_reserva
JOIN "Unidade" u ON u.id_unidade = ru.id_unidade
WHERE u.numero = '101'
  AND r.status NOT IN ('Cancelada', 'Não compareceu')
  AND ru.data_entrada < DATE '2026-11-29'
  AND ru.data_saida > DATE '2026-11-26';
```

#### Resultado Obtido

Ao tentar reservar a unidade **101** entre `2026-11-26` e `2026-11-29`, a consulta identifica uma reserva ativa existente, impedindo a operação para as datas solicitadas:

| id_reserva_unidade | id_reserva | unidade | data_entrada | data_saida | status |
| :---: | :---: | :---: | :---: | :---: | :---: |
| 48 | 40 | 101 | 2026-11-24 | 2026-11-30 | Em hospedagem |
````[cite: 2, 3, 4, 6]
