-- This script is mounted into the coordinator's initialization directory.
-- It runs only when the dedicated Citus coordinator volume is initialized.
\set ON_ERROR_STOP on

-- Workers must know how to reach the coordinator before they are registered.
SELECT citus_set_coordinator_host('citus-coordinator', 5432);

SELECT citus_add_node('citus-worker-1', 5432);
SELECT citus_add_node('citus-worker-2', 5432);

-- The coordinator is ready only after both worker nodes are registered.
SELECT * FROM citus_get_active_worker_nodes();
