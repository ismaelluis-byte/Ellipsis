CREATE DATABASE taskcontrol;

-- Depois de criar a base de dados, conecte-se a taskcontrol e execute o restante script.

CREATE TABLE departamentos (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE utilizadores (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    senha_hash VARCHAR(100) NOT NULL,
    perfil VARCHAR(20) NOT NULL CHECK (perfil IN ('ADMIN', 'FUNCIONARIO')),
    cargo VARCHAR(100),
    departamento_id INTEGER REFERENCES departamentos(id),
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE atividades (
    id SERIAL PRIMARY KEY,
    departamento_id INTEGER NOT NULL REFERENCES departamentos(id),
    funcionario_id INTEGER NOT NULL REFERENCES utilizadores(id),
    supervisor_id INTEGER REFERENCES utilizadores(id),
    atividade VARCHAR(200) NOT NULL,
    data_inicio DATE NOT NULL,
    data_conclusao DATE,
    estado VARCHAR(20) NOT NULL DEFAULT 'EM_CURSO' CHECK (estado IN ('EM_CURSO', 'CONCLUIDO')),
    observacoes TEXT,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_atividades_funcionario ON atividades(funcionario_id);
CREATE INDEX idx_atividades_estado ON atividades(estado);

INSERT INTO departamentos (nome) VALUES
('Recursos Humanos'),
('Tecnologia'),
('Operações');

-- Senha: admin123
INSERT INTO utilizadores (nome, email, senha_hash, perfil, cargo, departamento_id)
VALUES (
    'Administrador',
    'admin@taskcontrol.local',
    '{PLAIN}admin123',
    'ADMIN',
    'Gestor do sistema',
    2
);
