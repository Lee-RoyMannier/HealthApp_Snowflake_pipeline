CREATE OR ALTER PROCEDURE common.enrich_data(table_name STRING, process_name STRING, graph_group_run_id STRING)
RETURNS STRING
LANGUAGE SQL
EXECUTE AS CALLER
AS 
$$
DECLARE
    concat_name STRING := CONCAT('staging.', :table_name);
    insert_exception EXCEPTION(-20001, 'error insert into the table');
BEGIN
    let nb_rows NUMBER := 0;

    INSERT INTO IDENTIFIER(:concat_name) (event_timestamp, log_trigger, process_id, message)
    WITH source AS (
        SELECT
            re.event_timestamp,
            common.get_log_trigger(re.message) as log_trigger,
            re.process_id,
            common.get_message(re.message) as message
        FROM
            raw.data_to_process re
        LEFT JOIN raw.data_anomaly da
        ON da.event_id = re.event_id
        LEFT JOIN raw.arrive_tardives at
        ON at.event_id = re.event_id
        WHERE re.process_name = :process_name 
        AND da.event_id IS NULL
        AND at.event_id IS NULL
    )
    SELECT
        event_timestamp,
        log_trigger,
        process_id,
        message
    FROM
        source;

    nb_rows := SQLROWCOUNT;
    CALL enrich_logging(:table_name, :graph_group_run_id, :nb_rows, NULL);

    EXCEPTION
        WHEN OTHER THEN
            CALL enrich_logging(:table_name, :graph_group_run_id, NULL, :SQLERRM);
        RAISE insert_exception;

    return nb_rows;
END
$$;

create or alter procedure common.data_quality()
RETURNS STRING
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
BEGIN
    let nb_row_anomaly NUMBER := 0;
    
    INSERT INTO raw.data_anomaly(event_id,  process_name, is_valid_timestamp, is_valid_process_name)
    WITH source AS
    (
        select 
            event_id,
            process_name,
            common.is_valid_timestamp(event_timestamp) as is_valid_timestamp,
            common.is_valid_process_name(process_name) as is_valid_process_name
        FROM
            raw.data_to_process
        
    )
    select
        event_id,
        process_name,
        is_valid_timestamp,
        is_valid_process_name
    from
        source
    where is_valid_timestamp = FALSE OR is_valid_process_name = FALSE;

    nb_row_anomaly := :SQLROWCOUNT;
    return :nb_row_anomaly;
    
END
$$;

CREATE OR ALTER PROCEDURE common.enrich_logging(table_name STRING, graph_group_run_id STRING, nb_rows NUMBER, error_message STRING)
RETURNS STRING
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
    INSERT INTO common.logging (table_name, graph_group_run_id, nb_rows, error_message)
    VALUES (:table_name, :graph_group_run_id, :nb_rows, :error_message);
$$;

CREATE OR ALTER PROCEDURE common.charge_data()
RETURNS STRING
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
    insert into raw.data_to_process (event_timestamp, process_name, process_id, message, event_id)
    select event_timestamp, process_name, process_id, message, event_id FROM raw.event_stream;
$$;

CREATE OR ALTER PROCEDURE common.finalize_transformation(graph_run_group_id STRING, started_at TIMESTAMP)
RETURNS STRING
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
DECLARE
    insert_exception EXCEPTION(-20002, 'Exception in the transformation pipeline');
BEGIN
    let nb_errors NUMBER := 0;

    SELECT COUNT(*) INTO nb_errors
    FROM common.logging
    where graph_group_run_id = :graph_run_group_id AND error_message IS NOT NULL;

    INSERT INTO raw.transformation_pipeline_status (graph_run_group_id,started_at ,finished_at ,status)
    SELECT
        :graph_run_group_id as graph_run_group_id,
        :started_at as started_at,
        CURRENT_TIMESTAMP() as finished_at,
        IFF(:nb_errors>0, 'FAILED', 'SUCCEEDED') as status;

    IF (:nb_errors=0) THEN
        TRUNCATE TABLE raw.data_to_process;
    ELSE
        RAISE insert_exception;
    END IF;
        
END;
$$;

CREATE OR ALTER PROCEDURE common.detect_arrive_tardives()
RETURNS STRING
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
BEGIN

    INSERT INTO raw.arrive_tardives
    (
        event_id,
        process_name,
        event_timestamp,
        delay_days
    )
    SELECT
        event_id,
        process_name,
        event_timestamp,
        DATEDIFF(
            DAY,
            event_timestamp,
            CURRENT_TIMESTAMP()
        )
    FROM raw.data_to_process
    WHERE event_timestamp < DATEADD(DAY, -5, CURRENT_TIMESTAMP());

    RETURN SQLROWCOUNT;

END;
$$;