-- ============================================
-- OpenSource Content Studio
-- Database Initialization
-- PostgreSQL 16
-- ============================================

-- ============================================
-- 1. TOPICS
-- Crawled information from external sources
-- ============================================

CREATE TABLE IF NOT EXISTS topics (
    id BIGSERIAL PRIMARY KEY,

    source VARCHAR(100) NOT NULL,
    source_id TEXT,

    title TEXT NOT NULL,
    url TEXT NOT NULL UNIQUE,
    description TEXT,

    score INTEGER NOT NULL DEFAULT 0,

    status VARCHAR(30) NOT NULL
        DEFAULT 'collected',

    collected_at TIMESTAMPTZ NOT NULL
        DEFAULT NOW(),

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_topics_source
    ON topics(source);

CREATE INDEX IF NOT EXISTS idx_topics_status
    ON topics(status);

CREATE INDEX IF NOT EXISTS idx_topics_score
    ON topics(score DESC);

CREATE INDEX IF NOT EXISTS idx_topics_collected_at
    ON topics(collected_at DESC);


-- ============================================
-- 2. CONTENTS
-- AI-generated content
-- ============================================

CREATE TABLE IF NOT EXISTS contents (
    id BIGSERIAL PRIMARY KEY,

    topic_id BIGINT NOT NULL
        REFERENCES topics(id)
        ON DELETE CASCADE,

    content_type VARCHAR(50) NOT NULL,

    title TEXT NOT NULL,
    body TEXT NOT NULL,

    metadata JSONB NOT NULL
        DEFAULT '{}'::jsonb,

    status VARCHAR(30) NOT NULL
        DEFAULT 'draft',

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT NOW(),

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_contents_topic
    ON contents(topic_id);

CREATE INDEX IF NOT EXISTS idx_contents_type
    ON contents(content_type);

CREATE INDEX IF NOT EXISTS idx_contents_status
    ON contents(status);


-- ============================================
-- 3. VIDEOS
-- Video generation and rendering
-- ============================================

CREATE TABLE IF NOT EXISTS videos (
    id BIGSERIAL PRIMARY KEY,

    content_id BIGINT NOT NULL
        REFERENCES contents(id)
        ON DELETE CASCADE,

    script JSONB NOT NULL
        DEFAULT '{}'::jsonb,

    template VARCHAR(100)
        DEFAULT 'tech-news-short',

    video_path TEXT,

    duration_seconds INTEGER,

    resolution VARCHAR(30)
        DEFAULT '1080x1920',

    status VARCHAR(30) NOT NULL
        DEFAULT 'pending',

    error_message TEXT,

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT NOW(),

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_videos_content
    ON videos(content_id);

CREATE INDEX IF NOT EXISTS idx_videos_status
    ON videos(status);


-- ============================================
-- 4. PUBLICATIONS
-- Published content across platforms
-- ============================================

CREATE TABLE IF NOT EXISTS publications (
    id BIGSERIAL PRIMARY KEY,

    content_id BIGINT NOT NULL
        REFERENCES contents(id)
        ON DELETE CASCADE,

    platform VARCHAR(50) NOT NULL,

    external_id TEXT,
    published_url TEXT,

    status VARCHAR(30) NOT NULL
        DEFAULT 'pending',

    error_message TEXT,

    published_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT NOW(),

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT NOW(),

    CONSTRAINT publications_content_platform_unique
        UNIQUE(content_id, platform)
);

CREATE INDEX IF NOT EXISTS idx_publications_status
    ON publications(status);

CREATE INDEX IF NOT EXISTS idx_publications_platform
    ON publications(platform);


-- ============================================
-- 5. WORKFLOW EXECUTIONS
-- Application workflow tracking
-- ============================================

CREATE TABLE IF NOT EXISTS workflow_executions (
    id BIGSERIAL PRIMARY KEY,

    workflow_name VARCHAR(150) NOT NULL,

    topic_id BIGINT
        REFERENCES topics(id)
        ON DELETE SET NULL,

    status VARCHAR(30) NOT NULL
        DEFAULT 'pending',

    input_data JSONB
        DEFAULT '{}'::jsonb,

    output_data JSONB
        DEFAULT '{}'::jsonb,

    error_message TEXT,

    started_at TIMESTAMPTZ
        DEFAULT NOW(),

    completed_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_workflow_executions_name
    ON workflow_executions(workflow_name);

CREATE INDEX IF NOT EXISTS idx_workflow_executions_status
    ON workflow_executions(status);


-- ============================================
-- 6. UPDATED_AT TRIGGER
-- Automatically update modification timestamp
-- ============================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_topics_updated_at
BEFORE UPDATE ON topics
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

CREATE OR REPLACE TRIGGER trg_contents_updated_at
BEFORE UPDATE ON contents
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

CREATE OR REPLACE TRIGGER trg_videos_updated_at
BEFORE UPDATE ON videos
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

CREATE OR REPLACE TRIGGER trg_publications_updated_at
BEFORE UPDATE ON publications
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();
