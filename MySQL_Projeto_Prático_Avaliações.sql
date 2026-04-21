-- Para este projeto, simularemos um Sistema de Gestão de Vendas. O objetivo é aplicar as melhores práticas de otimização e automação discutidas no material.

-- 1. Modelagem e Criação da Estrutura

CREATE DATABASE sistema_vendas_final;
USE sistema_vendas_final;

CREATE TABLE clientes (
    id_cliente INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    data_cadastro DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE pedidos (
    id_pedido INT PRIMARY KEY AUTO_INCREMENT,
    id_cliente INT,
    valor_total DECIMAL(10,2),
    data_pedido DATETIME DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'Pendente',
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

-- 2. Otimização com Índices
-- Conforme o anexo, devemos criar índices para colunas frequentemente usadas em filtros e JOINs.
-- Otimiza a busca por nome de cliente e o relacionamento com pedidos
CREATE INDEX idx_cliente_nome ON clientes(nome);
CREATE INDEX idx_pedido_cliente ON pedidos(id_cliente);

-- 3. Análise de Performance (EXPLAIN)

EXPLAIN SELECT clientes.nome, pedidos.valor_total 
FROM clientes 
JOIN pedidos ON clientes.id_cliente = pedidos.id_cliente 
WHERE clientes.nome = 'Emerson';

-- 4. Consulta Avançada (JOIN + Agregação)

SELECT c.nome, SUM(p.valor_total) AS total_comprado
FROM clientes c
LEFT JOIN pedidos p ON c.id_cliente = p.id_cliente
GROUP BY c.id_cliente
HAVING total_comprado > 500;

-- 5. Subconsulta para Identificação de Destaques

SELECT nome FROM clientes 
WHERE id_cliente = (SELECT id_cliente FROM pedidos ORDER BY valor_total DESC LIMIT 1);

-- 6. Automação com Stored Procedure

DELIMITER //
CREATE PROCEDURE FinalizarPedido(IN p_id_pedido INT)
BEGIN
    UPDATE pedidos SET status = 'Finalizado' WHERE id_pedido = p_id_pedido;
END //
DELIMITER ;

-- 7. Segurança e Controle de Acesso

CREATE USER 'vendedor_user'@'localhost' IDENTIFIED BY 'Vendas@2026!';
GRANT SELECT, INSERT ON sistema_vendas_final.pedidos TO 'vendedor_user'@'localhost';

-- 8. Automação Reativa (Trigger) Garante que nenhum pedido seja criado com valor zero ou negativo.

DELIMITER //
CREATE TRIGGER tr_valida_valor_pedido
BEFORE INSERT ON pedidos
FOR EACH ROW
BEGIN
    IF NEW.valor_total <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Valor do pedido deve ser maior que zero';
    END IF;
END //
DELIMITER ;

-- 9. Exportação de Relatório (Lógica)

-- Nota: Requer permissões de escrita no diretório do servidor
SELECT * FROM pedidos INTO OUTFILE '/var/lib/mysql-files/relatorio_vendas.csv'
FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n';

-- 10. Backup de Segurança (Comando Terminal)

-- mysqldump -u root -p sistema_vendas_final > projeto_final_vendas.sql

