-- Consultas nativas Metabase. Substitua __ENTITY__ pela entidade desejada.

-- 1. Total de chamados pendentes
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT COUNT(*) AS valor FROM pend p;

-- 2. Tempo médio em pendência (dias)
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT ROUND(AVG(TIMESTAMPDIFF(SECOND,p.begin_waiting_date,NOW()))/86400,2) AS valor FROM pend p;

-- 3. Pendentes há mais de 30 dias
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT COUNT(CASE WHEN p.begin_waiting_date < NOW()-INTERVAL 30 DAY THEN 1 END) AS valor FROM pend p;

-- 4. Sem atualização há mais de 7 dias
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT COUNT(CASE WHEN p.date_mod < NOW()-INTERVAL 7 DAY THEN 1 END) AS valor FROM pend p;

-- 5. Sem atualização há mais de 15 dias
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT COUNT(CASE WHEN p.date_mod < NOW()-INTERVAL 15 DAY THEN 1 END) AS valor FROM pend p;

-- 6. Sem técnico atribuído
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT COUNT(CASE WHEN NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=p.id AND tu.type=2 AND tu.users_id>0) THEN 1 END) AS valor FROM pend p;

-- 7. Prazo nominal TTR vencido
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT COUNT(CASE WHEN p.time_to_resolve < NOW() THEN 1 END) AS valor FROM pend p;

-- 8. Percentual da carteira ativa em pendência (%)
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT ROUND(100.0*COUNT(CASE WHEN status=4 THEN 1 END)/NULLIF(COUNT(*),0),2) AS valor FROM base;

-- 9. Pendentes atuais por mês de abertura
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT m.competencia,COUNT(p.id) AS quantidade FROM (SELECT '2026-08' competencia UNION ALL SELECT '2026-09' UNION ALL SELECT '2026-10' UNION ALL SELECT '2026-11') m LEFT JOIN pend p ON DATE_FORMAT(p.date,'%Y-%m')=m.competencia GROUP BY m.competencia ORDER BY m.competencia;

-- 10. Pendentes por região
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT p.regiao AS categoria, COUNT(DISTINCT p.id) AS quantidade FROM pend p GROUP BY categoria ORDER BY quantidade DESC;

-- 11. Pendentes por localização
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT p.localizacao AS categoria,COUNT(DISTINCT p.id) AS total,COUNT(DISTINCT CASE WHEN p.date >= '2026-08-01' AND p.date < '2026-09-01' THEN p.id END) AS agosto,COUNT(DISTINCT CASE WHEN p.date >= '2026-09-01' AND p.date < '2026-10-01' THEN p.id END) AS setembro,COUNT(DISTINCT CASE WHEN p.date >= '2026-10-01' AND p.date < '2026-11-01' THEN p.id END) AS outubro,COUNT(DISTINCT CASE WHEN p.date >= '2026-11-01' AND p.date < '2026-12-01' THEN p.id END) AS novembro FROM pend p GROUP BY categoria ORDER BY total DESC;

-- 12. Pendentes por técnico
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico') AS categoria,COUNT(DISTINCT p.id) AS total,COUNT(DISTINCT CASE WHEN p.date >= '2026-08-01' AND p.date < '2026-09-01' THEN p.id END) AS agosto,COUNT(DISTINCT CASE WHEN p.date >= '2026-09-01' AND p.date < '2026-10-01' THEN p.id END) AS setembro,COUNT(DISTINCT CASE WHEN p.date >= '2026-10-01' AND p.date < '2026-11-01' THEN p.id END) AS outubro,COUNT(DISTINCT CASE WHEN p.date >= '2026-11-01' AND p.date < '2026-12-01' THEN p.id END) AS novembro FROM pend p LEFT JOIN glpi_tickets_users tu ON tu.tickets_id=p.id AND tu.type=2 AND tu.users_id>0 LEFT JOIN glpi_users u ON u.id=tu.users_id GROUP BY categoria ORDER BY total DESC;

-- 13. Pendentes por grupo técnico
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT COALESCE(g.name,'Sem grupo') AS categoria, COUNT(DISTINCT p.id) AS quantidade FROM pend p LEFT JOIN glpi_groups_tickets gt ON gt.tickets_id=p.id AND gt.type=2 LEFT JOIN glpi_groups g ON g.id=gt.groups_id GROUP BY categoria ORDER BY quantidade DESC;

-- 14. Pendentes por motivo direto
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT COALESCE(pr.name,'Sem motivo identificado') AS categoria, COUNT(DISTINCT p.id) AS quantidade FROM pend p LEFT JOIN glpi_pendingreasons_items pri ON pri.id=(SELECT MAX(x.id) FROM glpi_pendingreasons_items x WHERE x.items_id=p.id AND x.itemtype='Ticket') LEFT JOIN glpi_pendingreasons pr ON pr.id=pri.pendingreasons_id GROUP BY categoria ORDER BY quantidade DESC;

-- 15. Pendentes por categoria
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT COALESCE(c.completename,'Sem categoria') AS categoria, COUNT(DISTINCT p.id) AS quantidade FROM pend p LEFT JOIN glpi_itilcategories c ON c.id=p.itilcategories_id GROUP BY categoria ORDER BY quantidade DESC;

-- 16. Pendentes por prioridade
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT CASE p.priority WHEN 1 THEN 'Muito baixa' WHEN 2 THEN 'Baixa' WHEN 3 THEN 'Média' WHEN 4 THEN 'Alta' WHEN 5 THEN 'Muito alta' WHEN 6 THEN 'Crítica' ELSE 'Não definida' END AS categoria, COUNT(DISTINCT p.id) AS quantidade FROM pend p GROUP BY categoria ORDER BY quantidade DESC;

-- 17. Pendentes por tipo
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT CASE p.type WHEN 1 THEN 'Incidente' WHEN 2 THEN 'Requisição' ELSE 'Outro' END AS categoria, COUNT(DISTINCT p.id) AS quantidade FROM pend p GROUP BY categoria ORDER BY quantidade DESC;

-- 18. Aging desde a abertura
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT CASE WHEN p.date IS NULL THEN 'Sem data' WHEN p.date > NOW() THEN 'Data futura' WHEN p.date >= NOW()-INTERVAL 7 DAY THEN '01 | Até 7 dias' WHEN p.date >= NOW()-INTERVAL 15 DAY THEN '02 | 8 a 15 dias' WHEN p.date >= NOW()-INTERVAL 30 DAY THEN '03 | 16 a 30 dias' WHEN p.date >= NOW()-INTERVAL 60 DAY THEN '04 | 31 a 60 dias' WHEN p.date >= NOW()-INTERVAL 90 DAY THEN '05 | 61 a 90 dias' ELSE '06 | Acima de 90 dias' END AS categoria, COUNT(DISTINCT p.id) AS quantidade FROM pend p GROUP BY categoria ORDER BY quantidade DESC;

-- 19. Aging desde a entrada em pendência
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT CASE WHEN p.begin_waiting_date IS NULL THEN 'Sem data' WHEN p.begin_waiting_date > NOW() THEN 'Data futura' WHEN p.begin_waiting_date >= NOW()-INTERVAL 7 DAY THEN '01 | Até 7 dias' WHEN p.begin_waiting_date >= NOW()-INTERVAL 15 DAY THEN '02 | 8 a 15 dias' WHEN p.begin_waiting_date >= NOW()-INTERVAL 30 DAY THEN '03 | 16 a 30 dias' WHEN p.begin_waiting_date >= NOW()-INTERVAL 60 DAY THEN '04 | 31 a 60 dias' WHEN p.begin_waiting_date >= NOW()-INTERVAL 90 DAY THEN '05 | 61 a 90 dias' ELSE '06 | Acima de 90 dias' END AS categoria, COUNT(DISTINCT p.id) AS quantidade FROM pend p GROUP BY categoria ORDER BY quantidade DESC;

-- 20. Listagem detalhada de pendentes
WITH base AS (SELECT t.*,COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização') AS regiao,COALESCE(NULLIF(l.completename,''),'Sem localização') AS localizacao FROM glpi_tickets t LEFT JOIN glpi_locations l ON l.id=t.locations_id WHERE t.entities_id=__ENTITY__ AND t.is_deleted=0 AND t.status IN (1,2,3,4)
[[AND t.date >= {{inicio}}]]
[[AND t.date < DATE_ADD({{fim}}, INTERVAL 1 DAY)]]
[[AND COALESCE(NULLIF(SUBSTRING_INDEX(l.completename,' > ',1),''),'Sem localização')={{regiao}}]]
[[AND COALESCE(NULLIF(l.completename,''),'Sem localização')={{local}}]]
[[AND (EXISTS(SELECT 1 FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=t.id AND gt.type=2 AND g.name={{grupo}}) OR ({{grupo}}='Sem grupo' AND NOT EXISTS(SELECT 1 FROM glpi_groups_tickets gt WHERE gt.tickets_id=t.id AND gt.type=2)))]]
[[AND (EXISTS(SELECT 1 FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=t.id AND tu.type=2 AND COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico')={{tecnico}}) OR ({{tecnico}}='Sem técnico' AND NOT EXISTS(SELECT 1 FROM glpi_tickets_users tu WHERE tu.tickets_id=t.id AND tu.type=2 AND tu.users_id>0)))]]
), pend AS (SELECT * FROM base WHERE status=4)
SELECT p.id,p.name AS titulo,p.date AS abertura,p.begin_waiting_date AS inicio_pendencia,p.date_mod AS ultima_atualizacao,p.regiao,p.localizacao,p.time_to_resolve AS prazo_nominal,COALESCE(pr.name,'Sem motivo identificado') AS motivo,(SELECT GROUP_CONCAT(DISTINCT COALESCE(NULLIF(TRIM(CONCAT_WS(' ',u.firstname,u.realname)),''),u.name,'Sem técnico') SEPARATOR ' | ') FROM glpi_tickets_users tu JOIN glpi_users u ON u.id=tu.users_id WHERE tu.tickets_id=p.id AND tu.type=2) AS tecnicos,(SELECT GROUP_CONCAT(DISTINCT g.name SEPARATOR ' | ') FROM glpi_groups_tickets gt JOIN glpi_groups g ON g.id=gt.groups_id WHERE gt.tickets_id=p.id AND gt.type=2) AS grupos FROM pend p LEFT JOIN glpi_pendingreasons_items pri ON pri.id=(SELECT MAX(x.id) FROM glpi_pendingreasons_items x WHERE x.items_id=p.id AND x.itemtype='Ticket') LEFT JOIN glpi_pendingreasons pr ON pr.id=pri.pendingreasons_id ORDER BY p.begin_waiting_date,p.id;
