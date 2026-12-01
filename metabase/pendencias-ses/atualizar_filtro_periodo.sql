-- Metabase: substitui duas datas simples por um filtro de campo.
-- Informe @campo (ID do campo de abertura) antes da execução.
SET NAMES utf8mb4;
USE metabase;
CREATE TEMPORARY TABLE pend_periodo_guard(ok INT NOT NULL CHECK(ok=1));
START TRANSACTION;
SET @colecao=(SELECT id FROM collection WHERE entity_id='pendenciasBI000000001');
SET @dashboard=(SELECT id FROM report_dashboard WHERE entity_id='pendenciasBI000000002' AND collection_id=@colecao);
SET @fonte=(SELECT database_id FROM report_card WHERE entity_id='pendenciasBI000000010' AND collection_id=@colecao);
INSERT INTO pend_periodo_guard SELECT IF(
 @dashboard IS NOT NULL AND @campo IS NOT NULL
 AND EXISTS(SELECT 1 FROM metabase_field f JOIN metabase_table t ON t.id=f.table_id WHERE f.id=@campo AND f.name='date' AND t.name='glpi_tickets' AND t.db_id=@fonte)
 AND (SELECT COUNT(*) FROM report_card WHERE collection_id=@colecao AND entity_id REGEXP '^pendenciasBI0000000[12][0-9]$' AND database_id=@fonte AND JSON_LENGTH(parameters)=6 AND JSON_UNQUOTE(JSON_EXTRACT(parameters,'$[0].slug'))='inicio' AND JSON_UNQUOTE(JSON_EXTRACT(parameters,'$[1].slug'))='fim' AND LOCATE(CONCAT('[[AND t.date >= {{inicio}}]]',CHAR(10),'[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]'),JSON_UNQUOTE(JSON_EXTRACT(dataset_query,'$.stages[0].native')))>0)=20
 AND EXISTS(SELECT 1 FROM report_dashboard WHERE id=@dashboard AND JSON_LENGTH(parameters)=6 AND JSON_UNQUOTE(JSON_EXTRACT(parameters,'$[0].id'))='bd100000' AND JSON_UNQUOTE(JSON_EXTRACT(parameters,'$[1].id'))='bd100001')
 AND (SELECT COUNT(*) FROM report_dashboardcard dc JOIN report_card c ON c.id=dc.card_id WHERE dc.dashboard_id=@dashboard AND c.collection_id=@colecao AND c.entity_id REGEXP '^pendenciasBI0000000[12][0-9]$' AND JSON_LENGTH(dc.parameter_mappings)=6 AND JSON_UNQUOTE(JSON_EXTRACT(dc.parameter_mappings,'$[0].parameter_id'))='bd100000' AND JSON_UNQUOTE(JSON_EXTRACT(dc.parameter_mappings,'$[1].parameter_id'))='bd100001')=20
 ,1,0);
UPDATE report_card
SET dataset_query=JSON_SET(
 JSON_REMOVE(dataset_query,'$.stages[0]."template-tags".inicio','$.stages[0]."template-tags".fim'),
 '$.stages[0].native',REPLACE(JSON_UNQUOTE(JSON_EXTRACT(dataset_query,'$.stages[0].native')),CONCAT('[[AND t.date >= {{inicio}}]]',CHAR(10),'[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]'),'[[AND {{periodo}}]]'),
 '$.stages[0]."template-tags".periodo',JSON_OBJECT('name','periodo','id',JSON_UNQUOTE(JSON_EXTRACT(parameters,'$[0].id')),'display-name','Período de abertura','type','dimension','dimension',JSON_ARRAY('field',CAST(@campo AS UNSIGNED),NULL),'widget-type','date/all-options','alias','t.date')
 ),
 parameters=JSON_REMOVE(JSON_SET(parameters,'$[0]',JSON_OBJECT('id',JSON_UNQUOTE(JSON_EXTRACT(parameters,'$[0].id')),'name','Período de abertura','slug','periodo','type','date/all-options','target',JSON_ARRAY('dimension',JSON_ARRAY('template-tag','periodo')))),'$[1]'),
 updated_at=NOW(6)
WHERE collection_id=@colecao AND entity_id REGEXP '^pendenciasBI0000000[12][0-9]$';
INSERT INTO pend_periodo_guard SELECT IF(ROW_COUNT()=20,1,0);
UPDATE report_dashboardcard dc JOIN report_card c ON c.id=dc.card_id
SET dc.parameter_mappings=JSON_REMOVE(JSON_SET(dc.parameter_mappings,'$[0]',JSON_OBJECT('parameter_id','bd100000','card_id',c.id,'target',JSON_ARRAY('dimension',JSON_ARRAY('template-tag','periodo')))),'$[1]')
WHERE dc.dashboard_id=@dashboard AND c.collection_id=@colecao AND c.entity_id REGEXP '^pendenciasBI0000000[12][0-9]$';
INSERT INTO pend_periodo_guard SELECT IF(ROW_COUNT()=20,1,0);
UPDATE report_dashboard SET parameters=JSON_REMOVE(JSON_SET(parameters,'$[0]',JSON_OBJECT('id','bd100000','name','Período de abertura','slug','periodo','type','date/all-options','sectionId','date')),'$[1]'),updated_at=NOW(6) WHERE id=@dashboard;
INSERT INTO pend_periodo_guard SELECT IF(ROW_COUNT()=1,1,0);
-- Gráfico mensal: acompanha o período escolhido, incluindo competências futuras.
-- Meses sem pendentes não aparecem; não é saldo histórico.
UPDATE report_card SET dataset_query=JSON_SET(dataset_query,'$.stages[0].native',CONCAT(SUBSTRING_INDEX(JSON_UNQUOTE(JSON_EXTRACT(dataset_query,'$.stages[0].native')),'SELECT m.competencia,',1),'SELECT DATE_FORMAT(p.date, ''%Y-%m'') AS competencia, COUNT(*) AS quantidade FROM pend p GROUP BY competencia ORDER BY competencia')),updated_at=NOW(6)
WHERE collection_id=@colecao AND entity_id='pendenciasBI000000018' AND LOCATE('SELECT m.competencia,',JSON_UNQUOTE(JSON_EXTRACT(dataset_query,'$.stages[0].native')))>0;
INSERT INTO pend_periodo_guard SELECT IF(ROW_COUNT()=1,1,0);
INSERT INTO pend_periodo_guard SELECT IF((SELECT COUNT(*) FROM report_card WHERE collection_id=@colecao AND entity_id REGEXP '^pendenciasBI0000000[12][0-9]$' AND JSON_VALID(dataset_query) AND JSON_LENGTH(parameters)=5 AND JSON_UNQUOTE(JSON_EXTRACT(dataset_query,'$.stages[0]."template-tags".periodo.type'))='dimension')=20,1,0);
COMMIT;
SELECT @dashboard AS dashboard_id,JSON_LENGTH(parameters) AS filtros FROM report_dashboard WHERE id=@dashboard;
SELECT COUNT(*) AS perguntas_atualizadas FROM report_card WHERE collection_id=@colecao AND entity_id REGEXP '^pendenciasBI0000000[12][0-9]$' AND JSON_LENGTH(parameters)=5;
