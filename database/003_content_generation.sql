CREATE TABLE IF NOT EXISTS content_queue (
    id BIGSERIAL PRIMARY KEY,

    topic_id BIGINT NOT NULL UNIQUE
        REFERENCES topics(id)
        ON DELETE CASCADE,

    batch_id VARCHAR(100),

    content_prompt TEXT NOT NULL,

    status VARCHAR(30) NOT NULL
        DEFAULT 'pending',

    priority INTEGER NOT NULL DEFAULT 0,

    error_message TEXT,

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT NOW(),

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT NOW(),

    CONSTRAINT content_queue_status_check
        CHECK (
            status IN (
                'pending',
                'in_progress',
                'completed',
                'failed'
            )
        )
);

CREATE INDEX IF NOT EXISTS idx_content_queue_status
    ON content_queue(status);

CREATE INDEX IF NOT EXISTS idx_content_queue_priority
    ON content_queue(priority DESC);