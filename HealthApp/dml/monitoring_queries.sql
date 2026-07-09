SELECT *
FROM TABLE(
    INFORMATION_SCHEMA.COPY_HISTORY(
        TABLE_NAME => 'raw.raw_events',
        START_TIME => DATEADD('hours', -1, CURRENT_TIMESTAMP())
    )
);

SELECT
    *
FROM
    table(information_schema.task_history(
    SCHEDULED_TIME_RANGE_START=> DATEADD('minute', -3, current_timestamp())
    ));