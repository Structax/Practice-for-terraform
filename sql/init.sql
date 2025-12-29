-- sql/init.sql

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE posts (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    title VARCHAR(100),
    content TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO users (username, email) VALUES
('alice', 'alice@example.com'),
('bob', 'bob@example.com'),
('charlotte', 'charlotte@elegant.io');

INSERT INTO posts (user_id, title, content) VALUES
(1, 'Welcome to Wonderland', 'This is Alice’s first post.'),
(2, 'The Labyrinth', 'Bob reports on his latest maze run.'),
(3, 'Afternoon Tea Thoughts', 'A quiet reflection by Charlotte.');