-- ============================================================
-- OpenSource Content Studio
-- Migration 002: Copilot Research
-- PostgreSQL 16
--
-- Workflow:
-- WF03A: Research Preparation
-- Copilot Premium: Manual Research
-- WF03B: Research Import
-- ============================================================


-- ============================================================
-- 1. RESEARCH QUEUE
-- Stores research prompts awaiting Copilot processing
-- ============================================================

CREATE TABLE IF NOT EXISTS research_queue (
    id BIGSERIAL PRIMARY KEY,

    topic_id BIGINT NOT NULL UNIQUE
        REFERENCES topics(id)
        ON DELETE CASCADE,

    research_prompt TEXT NOT NULL,

    status VARCHAR(30) NOT NULL
        DEFAULT 'pending',

    priority INTEGER NOT NULL
        DEFAULT 0,

    error_message TEXT,

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT NOW(),

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT NOW(),

    CONSTRAINT research_queue_status_check
        CHECK (
            status IN (
                'pending',
                'in_progress',
                'completed',
                'failed'
            )
        )
);


-- Research queue indexes

CREATE INDEX IF NOT EXISTS idx_research_queue_status
    ON research_queue(status);

CREATE INDEX IF NOT EXISTS idx_research_queue_priority
    ON research_queue(priority DESC);

CREATE INDEX IF NOT EXISTS idx_research_queue_created_at
    ON research_queue(created_at ASC);

CREATE INDEX IF NOT EXISTS idx_research_queue_pending
    ON research_queue(priority DESC, created_at ASC)
    WHERE status = 'pending';


-- ============================================================
-- 2. TOPIC RESEARCH
-- Stores structured research results from Copilot Premium
-- ============================================================

CREATE TABLE IF NOT EXISTS topic_research (
    id BIGSERIAL PRIMARY KEY,

    topic_id BIGINT NOT NULL UNIQUE
        REFERENCES topics(id)
        ON DELETE CASCADE,

    provider VARCHAR(50) NOT NULL
        DEFAULT 'copilot',

    model VARCHAR(100) NOT NULL
        DEFAULT 'copilot-premium',

    summary TEXT NOT NULL,

    key_features JSONB NOT NULL
        DEFAULT '[]'::jsonb,

    use_cases JSONB NOT NULL
        DEFAULT '[]'::jsonb,

    limitations JSONB NOT NULL
        DEFAULT '[]'::jsonb,

    content_angles JSONB NOT NULL
        DEFAULT '[]'::jsonb,

    relevance_score INTEGER NOT NULL
        DEFAULT 0,

    verification_status VARCHAR(30) NOT NULL
        DEFAULT 'needs_review',

    sources JSONB NOT NULL
        DEFAULT '[]'::jsonb,

    raw_response JSONB,

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT NOW(),

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT NOW(),

    CONSTRAINT topic_research_score_check
        CHECK (
            relevance_score BETWEEN 0 AND 100
        ),

    CONSTRAINT topic_research_verification_check
        CHECK (
            verification_status IN (
                'needs_review',
                'verified',
                'rejected'
            )
        ),

    CONSTRAINT topic_research_features_array_check
        CHECK (
            jsonb_typeof(key_features) = 'array'
        ),

    CONSTRAINT topic_research_use_cases_array_check
        CHECK (
            jsonb_typeof(use_cases) = 'array'
        ),

    CONSTRAINT topic_research_limitations_array_check
        CHECK (
            jsonb_typeof(limitations) = 'array'
        ),

    CONSTRAINT topic_research_content_angles_array_check
        CHECK (
            jsonb_typeof(content_angles) = 'array'
        ),

    CONSTRAINT topic_research_sources_array_check
        CHECK (
            jsonb_typeof(sources) = 'array'
        )
);


-- Research indexes

CREATE INDEX IF NOT EXISTS idx_topic_research_score
    ON topic_research(relevance_score DESC);

CREATE INDEX IF NOT EXISTS idx_topic_research_verification
    ON topic_research(verification_status);

CREATE INDEX IF NOT EXISTS idx_topic_research_provider
    ON topic_research(provider);

CREATE INDEX IF NOT EXISTS idx_topic_research_created_at
    ON topic_research(created_at DESC);


-- ============================================================
-- 3. AUTOMATIC UPDATED_AT
-- Reuse the trigger function from database/init.sql
-- ============================================================

CREATE OR REPLACE TRIGGER trg_research_queue_updated_at
BEFORE UPDATE ON research_queue
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();


CREATE OR REPLACE TRIGGER trg_topic_research_updated_at
BEFORE UPDATE ON topic_research
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();


-- ============================================================
-- 4. RESEARCH QUEUE VIEW
-- Provides an overview of pending research tasks
-- ============================================================

CREATE OR REPLACE VIEW v_pending_research AS
SELECT
    q.id AS queue_id,
    q.topic_id,

    t.source,
    t.title,
    t.url,
    t.description,
    t.score AS source_score,

    q.research_prompt,
    q.priority,
    q.status,

    q.created_at

FROM research_queue q

INNER JOIN topics t
    ON t.id = q.topic_id

WHERE q.status = 'pending';


-- ============================================================
-- 5. COMPLETED RESEARCH VIEW
-- Provides research results for downstream workflows
-- ============================================================

CREATE OR REPLACE VIEW v_completed_research AS
SELECT
    r.id AS research_id,
    r.topic_id,

    t.source,
    t.title,
    t.url,

    r.provider,
    r.model,

    r.summary,
    r.key_features,
    r.use_cases,
    r.limitations,
    r.content_angles,

    r.relevance_score,
    r.verification_status,
    r.sources,

    r.created_at

FROM topic_research r

INNER JOIN topics t
    ON t.id = r.topic_id

INNER JOIN research_queue q
    ON q.topic_id = r.topic_id

WHERE q.status = 'completed';


-- ============================================================
-- 6. MIGRATION VERIFICATION
-- ============================================================

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.tables
        WHERE table_schema = 'public'
          AND table_name = 'research_queue'
    ) THEN
        RAISE EXCEPTION
            'Migration failed: research_queue missing';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.tables
        WHERE table_schema = 'public'
          AND table_name = 'topic_research'
    ) THEN
        RAISE EXCEPTION
            'Migration failed: topic_research missing';
    END IF;

    RAISE NOTICE
        'Migration 002 completed successfully';
END;
$$;