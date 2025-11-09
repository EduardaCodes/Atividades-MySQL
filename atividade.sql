-- ATIVIDADE - LABORATÓRIO DE BANCO DE DADOS

USE SalaDeAula;

-- 1) O que você achou da forma como o banco foi populado (arquivo sala-dml.sql)? 
-- Há formas melhores de ter feito esse preenchimento? Como? 
-- Como melhorar esse script usando comandos TCL? -- Obs.: Essa questão é discursiva, não envie códigos nela.

-- O arquivo sala-dml.sql utiliza múltiplos INSERTs simples.
-- Embora funcional, não é eficiente para grandes volumes.
-- Poderia-se usar:
--   - Transações (START TRANSACTION / COMMIT)
--   - LOAD DATA INFILE ou INSERTs em lote
--   - Triggers/TCL para controle de falhas
--   - CSVs externos e variáveis para melhor manutenção.

-- -----------------------------------------------------

-- 2) É mais comum buscar pessoas por documentos, crie um índice para CPF na tabela de Pessoa. (código de criação do índice)
-- CPF já possui índice único criado automaticamente pela restrição UNIQUE.
-- Nenhuma ação necessária.

-- ----------------------------------------------------	

-- 3) Em Avaliacao, há um campo TEXT, o campo ocorrencia, que contém ocorrências ocorridas durante as avaliações 
-- a) crie um FULLTEXT INDEX para esse campo, inclua o tipo_prova no índicext

ALTER TABLE Avaliacao
  ADD COLUMN tipo_prova_txt VARCHAR(10)
    GENERATED ALWAYS AS (tipo_prova) STORED,
  ADD FULLTEXT ft_avaliacao_tipo_ocorrencia (tipo_prova_txt, ocorrencia);

-- b) faça uma busca por suspeitas de cola na P3 utilizando apenas o índice
-- Exemplo de consulta:
-- SELECT ID, aluno_turma_id, tipo_prova, nota, ocorrencia
-- FROM Avaliacao
-- WHERE MATCH(tipo_prova_txt, ocorrencia)
--       AGAINST('+P3 +cola' IN BOOLEAN MODE);

-- ------------------------------------------------

-- 4) Quais os benefícios e cuidados com a criação desses índices?
-- Benefícios:
--   - Acelera buscas por texto (FULLTEXT) e igualdade (CPF)
--   - Melhora performance em consultas repetidas
-- Cuidados:
--   - Ocupa mais espaço e aumenta custo de escrita
--   - FULLTEXT ignora palavras curtas (stopwords)
--   - Manter índices apenas onde há real necessidade

-- ------------------------------------------------

-- 5) Crie uma VIEW que gere uma tabela virtual com os estudantes que estão regularmente matriculados e que não estão sob medidas disciplinares formais, 
-- mas possuem registros de ocorrências durante avaliações.DROP VIEW IF EXISTS vw_alunos_com_ocorrencias_regular;
CREATE VIEW vw_alunos_com_ocorrencias_regular AS
SELECT DISTINCT
  al.matricula AS aluno_matricula,
  p.ID AS pessoa_id,
  p.CPF,
  p.nome,
  al.status,
  at.turma_cod,
  av.ID AS avaliacao_id,
  av.tipo_prova,
  av.nota,
  av.ocorrencia
FROM Aluno al
JOIN Pessoa p ON p.ID = al.pessoa_id
JOIN Aluno_Turma at ON at.aluno_mat = al.matricula
JOIN Avaliacao av ON av.aluno_turma_id = at.ID
WHERE al.status = 'ativo'
  AND av.ocorrencia IS NOT NULL
  AND al.status NOT IN ('suspenso','expulso');

-- --------------------------------------------------

-- 6) Crie duas VIEWs, uma para apresentar os dados do professor (tabelas Professor e Pessoa) e outra para apresentar os dados dos alunos (tabelas Pessoa e Aluno).
-- Professores
DROP VIEW IF EXISTS vw_professores;
CREATE VIEW vw_professores AS
SELECT
  pr.matricula AS professor_matricula,
  pr.ativo,
  pr.pessoa_id,
  p.CPF,
  p.nome,
  p.data_nascimento,
  p.end_logradouro,
  p.end_numero,
  p.end_complemento,
  p.end_bairro,
  p.end_cidade,
  p.end_uf_sigla
FROM Professor pr
JOIN Pessoa p ON p.ID = pr.pessoa_id;

-- Alunos
DROP VIEW IF EXISTS vw_alunos;
CREATE VIEW vw_alunos AS
SELECT
  al.matricula AS aluno_matricula,
  al.status,
  al.dt_matricula,
  al.pessoa_id,
  p.CPF,
  p.nome,
  p.data_nascimento,
  p.end_logradouro,
  p.end_numero,
  p.end_complemento,
  p.end_bairro,
  p.end_cidade,
  p.end_uf_sigla
FROM Aluno al
JOIN Pessoa p ON p.ID = al.pessoa_id;

-- ---------------------------------------------------

-- 7) Crie uma ROLE Secretaria, que terá permissão de acesso a todo o banco, mas não poderá excluir nenhum dado.
CREATE ROLE IF NOT EXISTS 'Secretaria';
GRANT SELECT, INSERT, UPDATE, CREATE, ALTER, INDEX, EXECUTE, SHOW VIEW, CREATE VIEW, TRIGGER
  ON SalaDeAula.* TO 'Secretaria';
FLUSH PRIVILEGES;

-- --------------------------------------------------

-- 8) Crie um usuário Maria, Maria é secretária acadêmica, atribua os acesso de Secretaria a Maria.
CREATE USER IF NOT EXISTS 'maria'@'localhost' IDENTIFIED BY 'Maria123!';
GRANT 'Secretaria' TO 'maria'@'localhost';
SET DEFAULT ROLE 'Secretaria' TO 'maria'@'localhost';
FLUSH PRIVILEGES;

-- -------------------------------------------------

-- 9) Crie uma TRIGGER que zere a nota de uma avaliação caso seja inserida com uma ocorrência que justifique isso.
DROP TRIGGER IF EXISTS trg_avaliacao_before_insert;
DELIMITER $$
CREATE TRIGGER trg_avaliacao_before_insert
BEFORE INSERT ON Avaliacao
FOR EACH ROW
BEGIN
  DECLARE occ_lower TEXT;
  IF NEW.ocorrencia IS NOT NULL THEN
    SET occ_lower = LOWER(NEW.ocorrencia);
    IF occ_lower LIKE '%cola%' 
       OR occ_lower LIKE '%colou%'
       OR occ_lower LIKE '%uso de material%' 
       OR occ_lower LIKE '%saída não autorizada%' 
       OR occ_lower LIKE '%saida nao autorizada%' THEN
       SET NEW.nota = 0.0;
    END IF;
  END IF;
END$$
DELIMITER ;

-- --------------------------------------------------

-- 10) Crie uma TRIGGER que zere a nota de uma avaliação caso seja atualizada adicionando uma ocorrência que justifique isso.
DROP TRIGGER IF EXISTS trg_avaliacao_before_update;
DELIMITER $$
CREATE TRIGGER trg_avaliacao_before_update
BEFORE UPDATE ON Avaliacao
FOR EACH ROW
BEGIN
  DECLARE occ_lower TEXT;
  IF NEW.ocorrencia IS NOT NULL AND NEW.ocorrencia <> OLD.ocorrencia THEN
    SET occ_lower = LOWER(NEW.ocorrencia);
    IF occ_lower LIKE '%cola%' 
       OR occ_lower LIKE '%colou%'
       OR occ_lower LIKE '%uso de material%' 
       OR occ_lower LIKE '%saída não autorizada%' 
       OR occ_lower LIKE '%saida nao autorizada%' THEN
       SET NEW.nota = 0.0;
    END IF;
  END IF;
END$$
DELIMITER ;

-- ------------------------------------------------

-- 11) Crie uma (ou mais) FUNCTION que calcule a nota final por disciplina e aluno.
-- Regra: média P1,P2,P3; se houver 'Rec', usa o maior entre média e Rec.
DROP FUNCTION IF EXISTS fn_nota_final_por_aluno_turma;
DELIMITER $$
CREATE FUNCTION fn_nota_final_por_aluno_turma(p_aluno_turma_id INT)
RETURNS DECIMAL(4,2) DETERMINISTIC
BEGIN
  DECLARE v_p1 DECIMAL(3,1) DEFAULT NULL;
  DECLARE v_p2 DECIMAL(3,1) DEFAULT NULL;
  DECLARE v_p3 DECIMAL(3,1) DEFAULT NULL;
  DECLARE v_rec DECIMAL(3,1) DEFAULT NULL;
  DECLARE v_media DECIMAL(4,2);

  SELECT
    MAX(IF(tipo_prova='P1', nota, NULL)),
    MAX(IF(tipo_prova='P2', nota, NULL)),
    MAX(IF(tipo_prova='P3', nota, NULL)),
    MAX(IF(tipo_prova='Rec', nota, NULL))
  INTO v_p1, v_p2, v_p3, v_rec
  FROM Avaliacao
  WHERE aluno_turma_id = p_aluno_turma_id;

  SET v_media = (COALESCE(v_p1,0) + COALESCE(v_p2,0) + COALESCE(v_p3,0)) / 3.0;

  IF v_rec IS NOT NULL THEN
    RETURN ROUND(GREATEST(v_media, v_rec), 2);
  ELSE
    RETURN ROUND(v_media, 2);
  END IF;
END$$
DELIMITER ;

-- ------------------------------------------------

-- 12) Crie uma PROCEDURE que, caso o aluno tenha 3 ou mais ocorrências, deverá ser suspenso, caso esteja suspenso e tenha 9 ou mais ocorrências, expulso. verifica se esta correto
-- Regras:
--   - 3 ou mais ocorrências => suspenso
--   - Se já suspenso e >=9 ocorrências => expulso
DROP PROCEDURE IF EXISTS proc_aplicar_medidas;
DELIMITER $$
CREATE PROCEDURE proc_aplicar_medidas(IN p_aluno_mat VARCHAR(10))
BEGIN
  DECLARE v_count_ocorr INT DEFAULT 0;
  DECLARE v_status_current VARCHAR(50);

  SELECT COUNT(*) INTO v_count_ocorr
  FROM Avaliacao av
  JOIN Aluno_Turma at ON at.ID = av.aluno_turma_id
  WHERE at.aluno_mat = p_aluno_mat
    AND av.ocorrencia IS NOT NULL;

  SELECT status INTO v_status_current
  FROM Aluno
  WHERE matricula = p_aluno_mat
  LIMIT 1;

  IF v_count_ocorr >= 9 AND v_status_current = 'suspenso' THEN
    UPDATE Aluno SET status = 'expulso' WHERE matricula = p_aluno_mat;
  ELSEIF v_count_ocorr >= 3 THEN
    UPDATE Aluno SET status = 'suspenso' WHERE matricula = p_aluno_mat;
  END IF;
END$$
DELIMITER ;