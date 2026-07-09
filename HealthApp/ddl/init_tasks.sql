ALTER TASK common.charge_into_stream SUSPEND;


ALTER TASK common.finalize_transformation RESUME;
ALTER TASK common.data_anomaly RESUME;
ALTER TASK common.arrive_tardives RESUME;
ALTER TASK common.step_data_cache RESUME;
ALTER TASK common.step_sp_utils RESUME;
ALTER TASK common.hih_hi_health_data_insert_store RESUME;
ALTER TASK common.step_lsc RESUME;
ALTER TASK common.hih_hi_app_util RESUME;
ALTER TASK common.hih_hi_sync_util RESUME;
ALTER TASK common.step_notification_util RESUME;
ALTER TASK common.hih_hi_health_binder RESUME;
ALTER TASK common.hih_listener_manager RESUME;
ALTER TASK common.step_ext_sdm RESUME;
ALTER TASK common.hih_data_stat_manager RESUME;
ALTER TASK common.step_hgnh RESUME;
ALTER TASK common.step_stand_step_counter RESUME;
ALTER TASK common.step_flushable_step_data_cache RESUME;
ALTER TASK common.step_screen_util RESUME;
ALTER TASK common.step_stand_report_receiver RESUME;
ALTER TASK common.hih_hi_broadcast_util RESUME;
ALTER TASK common.step_stand_step_data_manager RESUME;
ALTER TASK common.hih_hi_sync_control RESUME;
ALTER TASK common.charge_into_stream RESUME;

EXECUTE TASK common.charge_into_stream;
