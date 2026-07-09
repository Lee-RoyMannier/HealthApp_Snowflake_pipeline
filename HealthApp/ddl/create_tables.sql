CREATE OR ALTER TABLE common.logging(
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP(),
    table_name STRING,
    graph_group_run_id STRING,
    nb_rows NUMBER DEFAULT NULL,
    error_message STRING DEFAULT NULL
);

CREATE OR ALTER TABLE raw.transformation_pipeline_status (
    graph_run_group_id STRING,
    started_at TIMESTAMP,
    finished_at TIMESTAMP_LTZ,
    status STRING
);

CREATE OR ALTER TABLE raw.data_anomaly
(
    event_id NUMBER,
    process_name STRING,
    is_valid_timestamp BOOLEAN,
    is_valid_process_name BOOLEAN,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR ALTER TABLE raw.data_to_process (
    event_timestamp TIMESTAMP,
    process_name STRING,
    process_id NUMBER,
    message STRING,
    event_id NUMBER
);

CREATE OR ALTER TABLE staging.step_data_cache ( -- process_name = 'Step_DataCache'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.step_sp_utils ( -- process_name = 'Step_SPUtils'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.hih_hi_health_data_insert_store ( -- process_name = 'HiH_HiHealthDataInsertStore'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.step_lsc ( -- process_name = 'Step_LSC'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.hih_hi_app_util ( -- process_name = 'HiH_HiAppUtil'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.hih_hi_sync_util ( -- process_name = 'HiH_HiSyncUtil'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.step_notification_util ( -- process_name = 'Step_NotificationUtil'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.hih_hi_health_binder ( -- process_name = 'HiH_HiHealthBinder'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.hih_listener_manager ( -- process_name = 'HiH_ListenerManager'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.step_ext_sdm ( -- process_name = 'Step_ExtSDM'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.hih_data_stat_manager ( -- process_name = 'HiH_DataStatManager'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.step_hgnh ( -- process_name = 'Step_HGNH'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.step_stand_step_counter ( -- process_name = 'Step_StandStepCounter'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.step_flushable_step_data_cache ( -- process_name = 'Step_FlushableStepDataCache'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.step_screen_util ( -- process_name = 'Step_ScreenUtil'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.step_stand_report_receiver ( -- process_name = 'Step_StandReportReceiver'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.hih_hi_broadcast_util ( -- process_name = 'HiH_HiBroadcastUtil'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.step_stand_step_data_manager ( -- process_name = 'Step_StandStepDataManager'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE staging.hih_hi_sync_control ( -- process_name = 'HiH_HiSyncControl'
    event_timestamp TIMESTAMP,
    log_trigger STRING,
    process_id NUMBER,
    message STRING
);

CREATE OR ALTER TABLE raw.arrive_tardives (
    event_id NUMBER,
    process_name STRING,
    event_timestamp TIMESTAMP,
    delay_days NUMBER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP()
);