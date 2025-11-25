-- Cleanup all workers and reset jobs
-- This allows server to process videos itself

-- Set worker_id to NULL for all jobs
UPDATE jobs SET worker_id = NULL;

-- Delete all workers
DELETE FROM worker_nodes;

-- Show result
SELECT 'All workers cleaned up!' AS status;

