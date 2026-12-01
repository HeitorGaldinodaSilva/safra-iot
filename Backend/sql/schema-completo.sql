SET FOREIGN_KEY_CHECKS=0;

CREATE TABLE IF NOT EXISTS `alerta` (
  `id` int NOT NULL AUTO_INCREMENT,
  `lavoura_id` int DEFAULT NULL,
  `previsao_id` int DEFAULT NULL,
  `titulo` varchar(150) NOT NULL,
  `categoria` enum('Modelos','Dados','Produção','Sistema','Propriedade','Segurança') NOT NULL,
  `prioridade` enum('Urgente','Alta','Média','Baixa','Informativo') NOT NULL,
  `mensagem` text NOT NULL,
  `status` enum('Ativo','Lido') DEFAULT 'Ativo',
  `data_hora` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `lavoura_id` (`lavoura_id`),
  KEY `previsao_id` (`previsao_id`),
  CONSTRAINT `alerta_ibfk_1` FOREIGN KEY (`lavoura_id`) REFERENCES `lavoura` (`id`),
  CONSTRAINT `alerta_ibfk_2` FOREIGN KEY (`previsao_id`) REFERENCES `previsao` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `alertas_leituras` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `device_id` varchar(50) NOT NULL,
  `leitura_id` bigint NOT NULL,
  `tipo` varchar(30) NOT NULL,
  `valor` decimal(5,2) NOT NULL,
  `limite_valor` decimal(5,2) NOT NULL,
  `criado_em` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_alertas_data` (`criado_em`)
) ENGINE=InnoDB AUTO_INCREMENT=66 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `dado_mercado` (
  `id` int NOT NULL AUTO_INCREMENT,
  `produto` varchar(50) NOT NULL,
  `preco` decimal(10,2) NOT NULL,
  `demanda` enum('Alta','Média','Baixa') NOT NULL,
  `data` date NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `dispositivo` (
  `id` int NOT NULL AUTO_INCREMENT,
  `usuario_id` int NOT NULL,
  `nome` varchar(80) NOT NULL,
  `canal_thingspeak` varchar(20) DEFAULT NULL,
  `intervalo_s` int NOT NULL DEFAULT '60',
  `limite_temp_max` decimal(5,2) NOT NULL DEFAULT '32.00',
  `criado_em` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `usuario_id` (`usuario_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `dispositivo_comando` (
  `id` int NOT NULL AUTO_INCREMENT,
  `dispositivo_id` int NOT NULL,
  `usuario_id` int NOT NULL,
  `comando` varchar(30) NOT NULL,
  `criado_em` datetime DEFAULT CURRENT_TIMESTAMP,
  `executado_em` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `lavoura` (
  `id` int NOT NULL AUTO_INCREMENT,
  `usuario_id` int NOT NULL,
  `nome` varchar(100) NOT NULL,
  `tipo` varchar(50) NOT NULL,
  `area_ha` decimal(10,2) NOT NULL,
  `status` enum('Preparação','Em desenvolvimento','Em produção','Em colheita') DEFAULT 'Preparação',
  `irrigacao` enum('Ativa','Inativa') DEFAULT 'Ativa',
  PRIMARY KEY (`id`),
  KEY `usuario_id` (`usuario_id`),
  CONSTRAINT `lavoura_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuario` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `leitura_climatica` (
  `id` int NOT NULL AUTO_INCREMENT,
  `lavoura_id` int NOT NULL,
  `temperatura` decimal(5,2) NOT NULL,
  `umidade` decimal(5,2) NOT NULL,
  `data_hora` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `lavoura_id` (`lavoura_id`),
  CONSTRAINT `leitura_climatica_ibfk_1` FOREIGN KEY (`lavoura_id`) REFERENCES `lavoura` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `leituras` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `device_id` varchar(50) NOT NULL,
  `temperatura` decimal(5,2) NOT NULL,
  `umidade` decimal(5,2) NOT NULL,
  `criado_em` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_leituras_dispositivo_data` (`device_id`,`criado_em`),
  KEY `idx_leituras_data` (`criado_em`)
) ENGINE=InnoDB AUTO_INCREMENT=108 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `limites_alertas` (
  `id` tinyint NOT NULL,
  `temp_max` decimal(5,2) NOT NULL,
  `umid_min` decimal(5,2) NOT NULL,
  `umid_max` decimal(5,2) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `log_sistema` (
  `id` int NOT NULL AUTO_INCREMENT,
  `usuario_id` int NOT NULL,
  `acao` varchar(150) NOT NULL,
  `tipo` enum('Login','Dados','Permissão','Usuário') NOT NULL,
  `descricao` varchar(255) DEFAULT NULL,
  `data_hora` datetime NOT NULL,
  `status` enum('Sucesso','Falha') DEFAULT 'Sucesso',
  PRIMARY KEY (`id`),
  KEY `usuario_id` (`usuario_id`),
  CONSTRAINT `log_sistema_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuario` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=361 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `lote` (
  `id` int NOT NULL AUTO_INCREMENT,
  `lavoura_id` int NOT NULL,
  `produto` varchar(50) NOT NULL,
  `volume_kg` decimal(10,2) NOT NULL,
  `destino` varchar(50) NOT NULL,
  `demanda` enum('Alta','Média','Baixa') NOT NULL,
  `preco_kg` decimal(10,2) NOT NULL,
  `progresso` int DEFAULT '0',
  `status` enum('Em andamento','Concluído','Cancelado') DEFAULT 'Em andamento',
  PRIMARY KEY (`id`),
  KEY `lavoura_id` (`lavoura_id`),
  CONSTRAINT `lote_ibfk_1` FOREIGN KEY (`lavoura_id`) REFERENCES `lavoura` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `modelo_execucao` (
  `id` int NOT NULL AUTO_INCREMENT,
  `modelo_id` varchar(40) NOT NULL,
  `executado_em` datetime NOT NULL,
  `versao_num` int DEFAULT NULL,
  `status` varchar(20) DEFAULT NULL,
  `precisao` double DEFAULT NULL,
  `metrica_valor` double DEFAULT NULL,
  `baseline_valor` double DEFAULT NULL,
  `erro` text,
  PRIMARY KEY (`id`),
  KEY `ix_modelo_execucao_modelo_id` (`modelo_id`)
) ENGINE=InnoDB AUTO_INCREMENT=36 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `modelo_preditivo` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `precisao` decimal(5,2) NOT NULL,
  `versao` varchar(20) NOT NULL,
  `status` enum('Ativo','Atenção','Em treinamento') DEFAULT 'Em treinamento',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `modelo_registro` (
  `id` varchar(40) NOT NULL,
  `nome` varchar(80) NOT NULL,
  `tipo` varchar(30) NOT NULL,
  `descricao` text,
  `status` varchar(20) NOT NULL,
  `versao_num` int NOT NULL,
  `algoritmo` varchar(120) DEFAULT NULL,
  `fonte_dados` varchar(160) DEFAULT NULL,
  `metrica_nome` varchar(30) DEFAULT NULL,
  `metrica_valor` double DEFAULT NULL,
  `baseline_valor` double DEFAULT NULL,
  `precisao` double DEFAULT NULL,
  `amostras_treino` int DEFAULT NULL,
  `amostras_teste` int DEFAULT NULL,
  `progresso` int NOT NULL,
  `treinado_em` datetime DEFAULT NULL,
  `duracao_s` double DEFAULT NULL,
  `observacao` text,
  `erro` text,
  `parametros` text,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `movimentacao_financeira` (
  `id` int NOT NULL AUTO_INCREMENT,
  `lavoura_id` int NOT NULL,
  `lote_id` int DEFAULT NULL,
  `descricao` varchar(150) NOT NULL,
  `categoria` enum('Venda','Insumos','Exportação','Logística') NOT NULL,
  `tipo` enum('Receita','Despesa') NOT NULL,
  `valor` decimal(12,2) NOT NULL,
  `data` date NOT NULL,
  `status` enum('Recebido','Pago','Pendente') DEFAULT 'Pendente',
  PRIMARY KEY (`id`),
  KEY `lavoura_id` (`lavoura_id`),
  KEY `lote_id` (`lote_id`),
  CONSTRAINT `movimentacao_financeira_ibfk_1` FOREIGN KEY (`lavoura_id`) REFERENCES `lavoura` (`id`),
  CONSTRAINT `movimentacao_financeira_ibfk_2` FOREIGN KEY (`lote_id`) REFERENCES `lote` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `perfil_permissao` (
  `perfil` varchar(20) NOT NULL,
  `recurso` varchar(30) NOT NULL,
  `permitido` tinyint(1) NOT NULL DEFAULT '1',
  `atualizado_em` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`perfil`,`recurso`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `preferencia_usuario` (
  `usuario_id` int NOT NULL,
  `notif_producao` tinyint(1) NOT NULL DEFAULT '1',
  `notif_clima` tinyint(1) NOT NULL DEFAULT '1',
  `notif_exportacao` tinyint(1) NOT NULL DEFAULT '1',
  `notif_relatorios` tinyint(1) NOT NULL DEFAULT '0',
  `idioma` enum('pt-BR','en') NOT NULL DEFAULT 'pt-BR',
  `unidade_peso` enum('kg','ton') NOT NULL DEFAULT 'kg',
  `unidade_area` enum('ha','m2') NOT NULL DEFAULT 'ha',
  `formato_data` enum('DD/MM/AAAA','MM/DD/AAAA') NOT NULL DEFAULT 'DD/MM/AAAA',
  `autenticacao_2fa` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`usuario_id`),
  CONSTRAINT `preferencia_usuario_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuario` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `previsao` (
  `id` int NOT NULL AUTO_INCREMENT,
  `lavoura_id` int NOT NULL,
  `modelo_id` int NOT NULL,
  `leitura_id` int NOT NULL,
  `mercado_id` int NOT NULL,
  `janela_inicio` date NOT NULL,
  `janela_fim` date NOT NULL,
  `data_geracao` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `lavoura_id` (`lavoura_id`),
  KEY `modelo_id` (`modelo_id`),
  KEY `leitura_id` (`leitura_id`),
  KEY `mercado_id` (`mercado_id`),
  CONSTRAINT `previsao_ibfk_1` FOREIGN KEY (`lavoura_id`) REFERENCES `lavoura` (`id`),
  CONSTRAINT `previsao_ibfk_2` FOREIGN KEY (`modelo_id`) REFERENCES `modelo_preditivo` (`id`),
  CONSTRAINT `previsao_ibfk_3` FOREIGN KEY (`leitura_id`) REFERENCES `leitura_climatica` (`id`),
  CONSTRAINT `previsao_ibfk_4` FOREIGN KEY (`mercado_id`) REFERENCES `dado_mercado` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `relatorio` (
  `id` int NOT NULL AUTO_INCREMENT,
  `responsavel_id` int NOT NULL,
  `nome` varchar(150) NOT NULL,
  `tipo` enum('Sistema','Usuários','Produção','Propriedades','Atividades') NOT NULL,
  `descricao` varchar(255) DEFAULT NULL,
  `periodo` enum('Semanal','Mensal','Trimestral') NOT NULL,
  `data` date NOT NULL,
  `status` enum('Disponível','Processando') DEFAULT 'Processando',
  PRIMARY KEY (`id`),
  KEY `responsavel_id` (`responsavel_id`),
  CONSTRAINT `relatorio_ibfk_1` FOREIGN KEY (`responsavel_id`) REFERENCES `usuario` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `usuario` (
  `id` int NOT NULL AUTO_INCREMENT,
  `perfil` enum('Produtor','Analista','Administrador') NOT NULL,
  `nome` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `telefone` varchar(20) DEFAULT NULL,
  `foto` mediumtext,
  `senha` varchar(100) NOT NULL,
  `senha_alterada_em` datetime DEFAULT NULL,
  `status` varchar(20) DEFAULT 'Ativo',
  `ultimo_acesso` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `usuario_2fa` (
  `usuario_id` int NOT NULL,
  `segredo_cifrado` varchar(255) NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT '0',
  `ultimo_passo` bigint NOT NULL DEFAULT '0',
  `criado_em` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`usuario_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `usuario_2fa_recuperacao` (
  `id` int NOT NULL AUTO_INCREMENT,
  `usuario_id` int NOT NULL,
  `codigo_hash` char(64) NOT NULL,
  `usado_em` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `usuario_id` (`usuario_id`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SET FOREIGN_KEY_CHECKS=1;
