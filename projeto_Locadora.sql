CREATE TABLE usuario (
    id_usuario INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    email VARCHAR(120) NOT NULL UNIQUE,
    telefone VARCHAR(15) NULL,
    data_nascimento DATE NOT NULL,
    endereco VARCHAR(200) NOT NULL,
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //
CREATE TRIGGER trg_valida_data_nascimento
BEFORE INSERT ON usuario
FOR EACH ROW
BEGIN
    IF NEW.data_nascimento > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Data de nascimento não pode ser no futuro.';
    END IF;
END;
//
DELIMITER ;

CREATE TABLE veiculo (
    id_veiculo INT PRIMARY KEY AUTO_INCREMENT,
    modelo VARCHAR(80) NOT NULL,
    marca VARCHAR(50) NOT NULL,
    placa CHAR(7) NOT NULL UNIQUE,
    ano YEAR NOT NULL,
    categoria VARCHAR(30) NOT NULL,
    status ENUM('Disponível','Alugado','Manutenção') DEFAULT 'Disponível',
    valor_diaria DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_ano CHECK (ano >= 2000),
    CONSTRAINT chk_valor_diaria CHECK (valor_diaria > 0)
);

CREATE TABLE aluguel (
    id_aluguel INT PRIMARY KEY AUTO_INCREMENT,
    id_usuario INT NOT NULL,
    id_veiculo INT NOT NULL,
    data_inicio DATE NOT NULL,
    data_fim DATE,
    valor_total DECIMAL(10,2),
    status ENUM('Ativo','Concluído','Cancelado') DEFAULT 'Ativo',
    CONSTRAINT fk_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_veiculo FOREIGN KEY (id_veiculo) REFERENCES veiculo(id_veiculo)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_datas CHECK (data_fim IS NULL OR data_fim >= data_inicio)
);

DELIMITER //
CREATE TRIGGER trg_calcular_valor_total
BEFORE INSERT ON aluguel
FOR EACH ROW
BEGIN
    DECLARE v_diaria DECIMAL(10,2);
    DECLARE v_dias INT;

    SELECT valor_diaria INTO v_diaria
    FROM veiculo WHERE id_veiculo = NEW.id_veiculo;

    IF NEW.data_fim IS NOT NULL THEN
        SET v_dias = DATEDIFF(NEW.data_fim, NEW.data_inicio);
        SET NEW.valor_total = v_diaria * v_dias;
    ELSE
        SET NEW.valor_total = NULL;
    END IF;
END;
//
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_update_valor_total
BEFORE UPDATE ON aluguel
FOR EACH ROW
BEGIN
    DECLARE v_diaria DECIMAL(10,2);
    DECLARE v_dias INT;

    SELECT valor_diaria INTO v_diaria
    FROM veiculo WHERE id_veiculo = NEW.id_veiculo;

    IF NEW.data_fim IS NOT NULL THEN
        SET v_dias = DATEDIFF(NEW.data_fim, NEW.data_inicio);
        SET NEW.valor_total = v_diaria * v_dias;
    ELSE
        SET NEW.valor_total = NULL;
    END IF;
END;
//
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_aluguel_inserido
AFTER INSERT ON aluguel
FOR EACH ROW
BEGIN
    UPDATE veiculo
    SET status = 'Alugado'
    WHERE id_veiculo = NEW.id_veiculo;
END;
//
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_aluguel_atualizado
AFTER UPDATE ON aluguel
FOR EACH ROW
BEGIN
    IF NEW.status IN ('Concluído','Cancelado') THEN
        UPDATE veiculo
        SET status = 'Disponível'
        WHERE id_veiculo = NEW.id_veiculo;
    END IF;
END;
//
DELIMITER ;

(Extra não sei se prevcisa vi que usa ele para mostrar as tabelas)

SHOW TABLES;

DESCRIBE usuario;
DESCRIBE veiculo;
DESCRIBE aluguel;

