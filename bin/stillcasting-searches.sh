#!/bin/bash
# What visitors search for on stillcasting.app (table search_log, read-only).
#   stillcasting-searches.sh [days, default 7]
D=${1:-7}; [[ $D =~ ^[0-9]+$ ]] || { echo "usage: $0 [days]"; exit 1; }
ssh -i ~/.ssh/oci-mas.key ubuntu@130.61.219.74 'docker exec -i stillcasting-postgres-1 sh -c "psql -q -U \$POSTGRES_USER -d \$POSTGRES_DB -P footer=off"' <<Q
CREATE TEMP VIEW s AS SELECT * FROM search_log WHERE created_at > now() - interval '$D days';
SET default_transaction_read_only = on;
\echo == Searches in the last $D days
SELECT count(*) searches, count(DISTINCT lower(query)) distinct_queries, count(picked_slug) opened_a_result, count(*) FILTER (WHERE results = 0) no_results FROM s;
\echo == Films and series opened from search
SELECT t.name, t.year, count(*) n FROM s JOIN titles t ON t.slug = s.picked_slug WHERE picked_kind = 'title' GROUP BY 1, 2 ORDER BY n DESC, 1 LIMIT 25;
\echo == Actors opened from search
SELECT p.name, p.status, count(*) n FROM s JOIN persons p ON p.slug = s.picked_slug WHERE picked_kind = 'person' GROUP BY 1, 2 ORDER BY n DESC, 1 LIMIT 25;
\echo == What people typed
SELECT lower(query) query, count(*) n, max(results) results FROM s GROUP BY 1 ORDER BY n DESC, 1 LIMIT 40;
\echo == Searched, nothing found
SELECT lower(query) query, count(*) n, max(created_at)::date last FROM s WHERE results = 0 GROUP BY 1 ORDER BY n DESC, 1 LIMIT 25;
Q
