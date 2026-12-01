-- Repair modern MBQL field references on the pending tickets dashboard.
-- Set @campo to the opening date field ID before execution.
SET NAMES utf8mb4;
USE metabase;
CREATE TEMPORARY TABLE pend_mapping_guard(ok INT NOT NULL CHECK(ok=1));
START TRANSACTION;
SET @colecao=(SELECT id FROM collection WHERE entity_id='pendenciasBI000000001');
SET @dashboard=(SELECT id FROM report_dashboard WHERE collection_id=@colecao AND entity_id='pendenciasBI000000002');
SET @fonte=(SELECT database_id FROM report_card WHERE collection_id=@colecao AND entity_id='pendenciasBI000000010');
INSERT INTO pend_mapping_guard SELECT IF(@dashboard IS NOT NULL AND @campo IS NOT NULL AND EXISTS(SELECT 1 FROM metabase_field f JOIN metabase_table t ON t.id=f.table_id WHERE f.id=@campo AND f.name='date' AND t.name='glpi_tickets' AND t.db_id=@fonte) AND (SELECT COUNT(*) FROM report_card WHERE collection_id=@colecao AND entity_id REGEXP '^pendenciasBI0000000[12][0-9]$' AND JSON_UNQUOTE(JSON_EXTRACT(dataset_query,'$.stages[0]."template-tags".periodo.type'))='dimension' AND JSON_UNQUOTE(JSON_EXTRACT(parameters,'$[0].slug'))='periodo')=20,1,0);
UPDATE report_card
SET dataset_query=JSON_SET(dataset_query,
 '$.stages[0]."template-tags".periodo.dimension',JSON_ARRAY('field',JSON_OBJECT('lib/uuid',UUID()),CAST(@campo AS UNSIGNED)),
 '$.stages[0]."template-tags".periodo.alias','t.date'),
 parameters=JSON_SET(parameters,'$[0].isMultiSelect',JSON_EXTRACT('true','$')),
 updated_at=NOW(6)
WHERE collection_id=@colecao AND entity_id REGEXP '^pendenciasBI0000000[12][0-9]$';
INSERT INTO pend_mapping_guard SELECT IF(ROW_COUNT()=20,1,0);
UPDATE report_dashboardcard dc JOIN report_card c ON c.id=dc.card_id
SET dc.parameter_mappings=JSON_SET(dc.parameter_mappings,
 '$[0].target',JSON_ARRAY('dimension',JSON_ARRAY('template-tag','periodo'),JSON_OBJECT('stage-number',0)),
 '$[0].card_id',c.id,
 '$[1].card_id',c.id,
 '$[2].card_id',c.id,
 '$[3].card_id',c.id,
 '$[4].card_id',c.id)
WHERE dc.dashboard_id=@dashboard AND c.collection_id=@colecao AND c.entity_id REGEXP '^pendenciasBI0000000[12][0-9]$' AND JSON_LENGTH(dc.parameter_mappings)=5 AND JSON_UNQUOTE(JSON_EXTRACT(dc.parameter_mappings,'$[0].parameter_id'))='bd100000';
INSERT INTO pend_mapping_guard SELECT IF((SELECT COUNT(*) FROM report_dashboardcard dc JOIN report_card c ON c.id=dc.card_id WHERE dc.dashboard_id=@dashboard AND c.collection_id=@colecao AND c.entity_id REGEXP '^pendenciasBI0000000[12][0-9]$' AND JSON_UNQUOTE(JSON_EXTRACT(dc.parameter_mappings,'$[0].target[1][1]'))='periodo' AND JSON_UNQUOTE(JSON_EXTRACT(dc.parameter_mappings,'$[0].target[2]."stage-number"'))='0')=20,1,0);
INSERT INTO pend_mapping_guard SELECT IF((SELECT COUNT(*) FROM report_card WHERE collection_id=@colecao AND entity_id REGEXP '^pendenciasBI0000000[12][0-9]$' AND JSON_UNQUOTE(JSON_EXTRACT(dataset_query,'$.stages[0]."template-tags".periodo.dimension[2]'))=CAST(@campo AS CHAR))=20,1,0);
COMMIT;
SELECT @dashboard AS dashboard_id,COUNT(*) AS perguntas_mapeadas FROM report_card WHERE collection_id=@colecao AND entity_id REGEXP '^pendenciasBI0000000[12][0-9]$' AND JSON_UNQUOTE(JSON_EXTRACT(dataset_query,'$.stages[0]."template-tags".periodo.dimension[2]'))=CAST(@campo AS CHAR);
