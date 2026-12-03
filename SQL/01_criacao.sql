CREATE TABLE IF NOT EXISTS "Hospede" (
	"id_hospede" INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
	"nome_completo" VARCHAR(128) NOT NULL,
	"documento" VARCHAR(32) NOT NULL UNIQUE,
	"data_nascimento" DATE NOT NULL,
	"nacionalidade" VARCHAR(50) NOT NULL DEFAULT 'Brasileira',
	"email" VARCHAR(128) UNIQUE,
	"telefone" VARCHAR(22),
	"cidade" VARCHAR(64),
	"estado" CHAR(2),
	"pais" VARCHAR(64) NOT NULL DEFAULT 'Brasil',
	"data_cadastro" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	"status" VARCHAR(16) NOT NULL DEFAULT 'Ativo',
	PRIMARY KEY("id_hospede")
);

CREATE TABLE IF NOT EXISTS "Categoria_Unidade" (
	"id_categoria" INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
	"nome" VARCHAR(64) NOT NULL UNIQUE,
	"descricao" VARCHAR(255),
	"capacidade" INTEGER NOT NULL,
	"diaria_fixa" NUMERIC(10,2) NOT NULL,
	PRIMARY KEY("id_categoria")
);

CREATE TABLE IF NOT EXISTS "Unidade" (
	"id_unidade" INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
	"id_categoria" INTEGER NOT NULL,
	"numero" VARCHAR(16) NOT NULL UNIQUE,
	"andar" VARCHAR(32),
	"status" VARCHAR(32) NOT NULL DEFAULT 'Disponível',
	"descricao" VARCHAR(255),
	PRIMARY KEY("id_unidade")
);

CREATE TABLE IF NOT EXISTS "Reserva" (
	"id_reserva" INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
	"id_hospede" INTEGER NOT NULL,
	"data_reserva" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	"data_entrada" DATE NOT NULL,
	"data_saida" DATE NOT NULL,
	"quantidade_adultos" INTEGER NOT NULL DEFAULT 1,
	"quantidade_criancas" INTEGER NOT NULL DEFAULT 0,
	"status" VARCHAR(20) NOT NULL DEFAULT 'Pendente',
	PRIMARY KEY("id_reserva")
);

CREATE TABLE IF NOT EXISTS "Reserva_Unidade" (
	"id_reserva_unidade" INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
	"id_reserva" INTEGER NOT NULL,
	"id_unidade" INTEGER NOT NULL,
	"data_entrada" DATE NOT NULL,
	"data_saida" DATE NOT NULL,
	"preco_dia" NUMERIC(10,2) NOT NULL,
	PRIMARY KEY("id_reserva_unidade"),
	CONSTRAINT "Reserva_Unidade_unique_0" UNIQUE ("id_reserva", "id_unidade")
);

CREATE TABLE IF NOT EXISTS "Forma_pagamento" (
	"id_forma" INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
	"nome" VARCHAR(64) NOT NULL UNIQUE,
	"status" VARCHAR(16) NOT NULL DEFAULT 'Ativo',
	PRIMARY KEY("id_forma")
);

CREATE TABLE IF NOT EXISTS "Pagamento" (
	"id_pagamento" INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
	"id_reserva" INTEGER NOT NULL,
	"id_forma" INTEGER NOT NULL,
	"tipo" VARCHAR(16) NOT NULL,
	"valor" NUMERIC(10,2) NOT NULL,
	"data_pagamento" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	"status" VARCHAR(16) NOT NULL DEFAULT 'Pendente',
	"codigo" VARCHAR(64),
	PRIMARY KEY("id_pagamento")
);

CREATE TABLE IF NOT EXISTS "Servico" (
	"id_servico" INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
	"nome" VARCHAR(64) NOT NULL,
	"detalhamento" VARCHAR(255),
	"preco_unitario" NUMERIC(10,2) NOT NULL,
	"forma_pag" VARCHAR(32) NOT NULL,
	"status" VARCHAR(16) NOT NULL DEFAULT 'Ativo',
	PRIMARY KEY("id_servico")
);

CREATE TABLE IF NOT EXISTS "Consumo" (
	"id_consumo" INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
	"id_reserva" INTEGER NOT NULL,
	"id_reserva_unidade" INTEGER,
	"id_servico" INTEGER NOT NULL,
	"data_consumo" TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	"quantidade" INTEGER NOT NULL,
	"preco_unitario" NUMERIC(10,2) NOT NULL,
	"descricao" VARCHAR(255),
	PRIMARY KEY("id_consumo")
);

ALTER TABLE "Unidade"
ADD FOREIGN KEY("id_categoria") REFERENCES "Categoria_Unidade"("id_categoria")
ON UPDATE CASCADE ON DELETE RESTRICT;
ALTER TABLE "Reserva"
ADD FOREIGN KEY("id_hospede") REFERENCES "Hospede"("id_hospede")
ON UPDATE CASCADE ON DELETE RESTRICT;
ALTER TABLE "Reserva_Unidade"
ADD FOREIGN KEY("id_reserva") REFERENCES "Reserva"("id_reserva")
ON UPDATE CASCADE ON DELETE RESTRICT;
ALTER TABLE "Reserva_Unidade"
ADD FOREIGN KEY("id_unidade") REFERENCES "Unidade"("id_unidade")
ON UPDATE CASCADE ON DELETE RESTRICT;
ALTER TABLE "Pagamento"
ADD FOREIGN KEY("id_reserva") REFERENCES "Reserva"("id_reserva")
ON UPDATE CASCADE ON DELETE RESTRICT;
ALTER TABLE "Pagamento"
ADD FOREIGN KEY("id_forma") REFERENCES "Forma_pagamento"("id_forma")
ON UPDATE CASCADE ON DELETE RESTRICT;
ALTER TABLE "Consumo"
ADD FOREIGN KEY("id_reserva") REFERENCES "Reserva"("id_reserva")
ON UPDATE CASCADE ON DELETE RESTRICT;
ALTER TABLE "Consumo"
ADD FOREIGN KEY("id_servico") REFERENCES "Servico"("id_servico")
ON UPDATE CASCADE ON DELETE RESTRICT;
ALTER TABLE "Consumo"
ADD FOREIGN KEY("id_reserva_unidade") REFERENCES "Reserva_Unidade"("id_reserva_unidade")
ON UPDATE CASCADE ON DELETE RESTRICT;
