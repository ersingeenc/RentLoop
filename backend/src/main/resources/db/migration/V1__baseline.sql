-- Altyapı migration kontrolü. İş tabloları PROMPT-02 ile eklenecek.
CREATE TABLE rentloop_schema_marker (
    id integer PRIMARY KEY,
    note varchar(120) NOT NULL
);

INSERT INTO rentloop_schema_marker (id, note)
VALUES (1, 'RentLoop database initialized');
