BEGIN;

DO $$
DECLARE c record;
BEGIN
  IF to_regclass('public.contents') IS NULL
     OR to_regclass('public.topic_research') IS NULL THEN
    RAISE EXCEPTION 'WF03 tables missing';
  END IF;

  FOR c IN
    SELECT
      conname,
      pg_get_constraintdef(oid) AS def
    FROM pg_constraint
    WHERE conrelid = 'public.contents'::regclass
      AND contype = 'c'
      AND pg_get_constraintdef(oid) ILIKE '%status%'
  LOOP
    IF c.def NOT ILIKE '%rejected%' THEN
      RAISE EXCEPTION
        'Existing contents status constraint % needs manual migration: %',
        c.conname, c.def;
    END IF;
  END LOOP;

  FOR c IN
    SELECT
      conname,
      pg_get_constraintdef(oid) AS def
    FROM pg_constraint
    WHERE conrelid = 'public.topic_research'::regclass
      AND contype = 'c'
      AND pg_get_constraintdef(oid) ILIKE '%verification_status%'
  LOOP
    IF c.def NOT ILIKE '%verified%' THEN
      RAISE EXCEPTION
        'Existing verification constraint % needs manual migration: %',
        c.conname, c.def;
    END IF;
  END LOOP;
END $$;

CREATE TABLE IF NOT EXISTS content_review_history (
  id BIGSERIAL PRIMARY KEY,

  topic_id BIGINT NOT NULL
    REFERENCES topics(id),

  content_id BIGINT
    REFERENCES contents(id),

  action TEXT NOT NULL
    CHECK (
      action IN (
        'verify_research',
        'save_draft',
        'approve',
        'reject'
      )
    ),

  previous_status TEXT,
  new_status TEXT,

  reviewer TEXT NOT NULL,
  notes TEXT,

  created_at TIMESTAMPTZ NOT NULL
    DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS
  idx_review_history_topic_time
ON content_review_history(
  topic_id,
  created_at DESC
);

COMMIT;