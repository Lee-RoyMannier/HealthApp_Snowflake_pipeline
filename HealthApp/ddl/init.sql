
CREATE OR ALTER TABLE raw.raw_events (
    event_id INT AUTOINCREMENT,
    event_timestamp TIMESTAMP,
    process_name STRING,
    process_id NUMBER,
    message STRING
) CHANGE_TRACKING=TRUE;