-- OpenSource Content Studio
-- Migration 003: Content constraints

BEGIN;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM contents
        GROUP BY topic_id, content_type
        HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION
            'Duplicate topic_id/content_type rows exist';
    END IF;
END;
$$;

CREATE UNIQUE INDEX IF NOT EXISTS
    idx_contents_topic_type_unique
ON contents(topic_id, content_type);

COMMIT;