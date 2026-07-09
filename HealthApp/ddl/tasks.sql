CREATE OR ALTER TASK common.charge_into_stream
WAREHOUSE = my_wh
WHEN SYSTEM$STREAM_HAS_DATA('raw.event_stream')
AS
    CALL common.charge_data();

CREATE OR ALTER TASK common.finalize_transformation
WAREHOUSE = my_wh
FINALIZE = 'common.charge_into_stream'
AS
    CALL common.finalize_transformation(SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'),  SYSTEM$TASK_RUNTIME_INFO('LAST_SUCCESSFUL_TASK_GRAPH_ORIGINAL_SCHEDULED_TIMESTAMP'));


CREATE OR ALTER TASK common.data_anomaly
WAREHOUSE = my_wh
AFTER common.charge_into_stream
AS
    CALL common.data_quality();

CREATE OR ALTER TASK common.arrive_tardives
WAREHOUSE = my_wh
AFTER common.charge_into_stream
AS
  CALL common.detect_arrive_tardives();


CREATE OR ALTER TASK common.step_data_cache
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('STEP_DATA_CACHE', 'Step_DataCache',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));

CREATE OR ALTER TASK common.step_sp_utils
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('STEP_SP_UTILS', 'Step_SPUtils',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));

CREATE OR ALTER TASK common.hih_hi_health_data_insert_store
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS
    CALL common.enrich_data('HIH_HI_HEALTH_DATA_INSERT_STORE', 'HiH_HiHealthDataInsertStore',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));

CREATE OR ALTER TASK common.step_lsc
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('STEP_LSC', 'Step_LSC',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));

CREATE OR ALTER TASK common.hih_hi_app_util
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('HIH_HI_APP_UTIL', 'HiH_HiAppUtil',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));

CREATE OR ALTER TASK common.hih_hi_sync_util
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('HIH_HI_SYNC_UTIL', 'HiH_HiSyncUtil',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));


CREATE OR ALTER TASK common.step_notification_util
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('STEP_NOTIFICATION_UTIL', 'Step_NotificationUtil',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));


CREATE OR ALTER TASK common.hih_hi_health_binder
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('HIH_HI_HEALTH_BINDER', 'HiH_HiHealthBinder',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));


CREATE OR ALTER TASK common.hih_listener_manager
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('HIH_LISTENER_MANAGER', 'HiH_ListenerManager',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));


CREATE OR ALTER TASK common.step_ext_sdm
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('STEP_EXT_SDM', 'Step_ExtSDM',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));


CREATE OR ALTER TASK common.hih_data_stat_manager
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('HIH_DATA_STAT_MANAGER', 'HiH_DataStatManager',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));


CREATE OR ALTER TASK common.step_hgnh
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('STEP_HGNH', 'Step_HGNH',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));


CREATE OR ALTER TASK common.step_stand_step_counter
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('STEP_STAND_STEP_COUNTER', 'Step_StandStepCounter',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));


CREATE OR ALTER TASK common.step_flushable_step_data_cache
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('STEP_FLUSHABLE_STEP_DATA_CACHE', 'Step_FlushableStepDataCache',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));


CREATE OR ALTER TASK common.step_screen_util
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('STEP_SCREEN_UTIL', 'Step_ScreenUtil',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));


CREATE OR ALTER TASK common.step_stand_report_receiver
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('STEP_STAND_REPORT_RECEIVER', 'Step_StandReportReceiver',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));


CREATE OR ALTER TASK common.hih_hi_broadcast_util
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('HIH_HI_BROADCAST_UTIL', 'HiH_HiBroadcastUtil',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));


CREATE OR ALTER TASK common.step_stand_step_data_manager
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS 
    CALL common.enrich_data('STEP_STAND_STEP_DATA_MANAGER', 'Step_StandStepDataManager',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));


CREATE OR ALTER TASK common.hih_hi_sync_control
WAREHOUSE = my_wh
AFTER common.data_anomaly,common.arrive_tardives
AS
    CALL common.enrich_data('HIH_HI_SYNC_CONTROL', 'HiH_HiSyncControl',SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID'));





