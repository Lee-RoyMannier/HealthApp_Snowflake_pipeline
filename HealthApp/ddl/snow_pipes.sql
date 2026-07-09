CREATE or replace PIPE raw.raw_load_data_csv
    AUTO_INGEST = TRUE
    AS
    COPY INTO raw.raw_events (event_timestamp, process_name, process_id, message)
    FROM 
        (
            SELECT 
                $1 AS event_timestamp,
                $2 AS process_name,
                $3 AS process_id,
                $4 AS message
            FROM 
                @raw.internal_csv_stage
        )
    FILE_FORMAT = raw.csv_format;

CREATE or replace PIPE raw.raw_load_data_json
    AUTO_INGEST = TRUE
    AS
    COPY INTO raw.raw_events (process_name, message, process_id, event_timestamp)
    FROM 
    (
        SELECT 
            $1['Component']::STRING  AS process_name,
            $1['Content']::STRING AS message,
            $1['Pid']::NUMBER AS process_id,
            $1['Time']::TIMESTAMP AS event_timestamp
        FROM 
            @raw.internal_json_stage
    )
    FILE_FORMAT = raw.json_format;



