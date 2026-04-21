CREATE EXTENSION IF NOT EXISTS pg_trgm;

DROP TABLE IF EXISTS book;
CREATE TABLE book (
    book_id SERIAL PRIMARY KEY,
    title VARCHAR(255),
    author VARCHAR(100),
    genre VARCHAR(50),
    price DECIMAL(10,2),
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO book (title, author, genre, price, description)
SELECT 
    'Book Title ' || i,
    CASE WHEN i % 100 = 0 THEN 'J.K. Rowling' ELSE 'Author ' || i END,
    CASE 
        WHEN i % 5 = 0 THEN 'Fantasy'
        WHEN i % 5 = 1 THEN 'Sci-Fi'
        ELSE 'Romance'
    END,
    (random() * 100)::decimal(10,2),
    'Detailed description for book number ' || i
FROM generate_series(1, 100000) s(i);

EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Fantasy';
EXPLAIN ANALYZE SELECT * FROM book WHERE author ILIKE '%Rowling%';

CREATE INDEX idx_book_genre ON book(genre);
CREATE INDEX idx_book_author_trgm ON book USING gin (author gin_trgm_ops);
CREATE INDEX idx_book_description_fts ON book USING gin (to_tsvector('english', description));

EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Fantasy';
EXPLAIN ANALYZE SELECT * FROM book WHERE author ILIKE '%Rowling%';
EXPLAIN ANALYZE SELECT * FROM book WHERE to_tsvector('english', description) @@ to_tsquery('english', 'detailed');

CLUSTER book USING idx_book_genre;

EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Fantasy';