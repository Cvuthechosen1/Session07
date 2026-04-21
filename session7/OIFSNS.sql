CREATE EXTENSION IF NOT EXISTS pg_trgm;

DROP TABLE IF EXISTS post_like;
DROP TABLE IF EXISTS post;

CREATE TABLE post (
    post_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT,
    tags TEXT[],
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_public BOOLEAN DEFAULT TRUE
);

CREATE TABLE post_like (
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, post_id)
);

INSERT INTO post (user_id, content, tags, created_at, is_public)
SELECT 
    (random() * 1000)::int,
    'This is a sample post about ' || CASE WHEN i % 3 = 0 THEN 'SQL' ELSE 'Travel' END || ' content number ' || i,
    CASE 
        WHEN i % 3 = 0 THEN ARRAY['tech', 'sql']
        WHEN i % 3 = 1 THEN ARRAY['travel', 'nature']
        ELSE ARRAY['lifestyle']
    END,
    NOW() - (random() * INTERVAL '30 days'),
    CASE WHEN i % 10 = 0 THEN FALSE ELSE TRUE END
FROM generate_series(1, 50000) s(i);

EXPLAIN ANALYZE 
SELECT * FROM post 
WHERE is_public = TRUE AND content ILIKE '%sql%';

CREATE INDEX idx_post_content_lower ON post (LOWER(content) text_pattern_ops);
-- Hoặc sử dụng gin_trgm để tối ưu thực sự cho ILIKE %...%
CREATE INDEX idx_post_content_trgm ON post USING gin (content gin_trgm_ops);

EXPLAIN ANALYZE 
SELECT * FROM post 
WHERE is_public = TRUE AND content ILIKE '%sql%';

EXPLAIN ANALYZE 
SELECT * FROM post WHERE tags @> ARRAY['travel'];

CREATE INDEX idx_post_tags_gin ON post USING gin (tags);

EXPLAIN ANALYZE 
SELECT * FROM post WHERE tags @> ARRAY['travel'];

CREATE INDEX idx_post_recent_public 
ON post(created_at DESC) 
WHERE is_public = TRUE;

EXPLAIN ANALYZE 
SELECT * FROM post 
WHERE is_public = TRUE AND created_at > NOW() - INTERVAL '7 days';

CREATE INDEX idx_post_user_created ON post (user_id, created_at DESC);

EXPLAIN ANALYZE 
SELECT * FROM post 
WHERE user_id = 123 
ORDER BY created_at DESC;