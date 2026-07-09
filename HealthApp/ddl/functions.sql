CREATE OR ALTER FUNCTION common.get_log_trigger(message STRING)
RETURNS STRING
LANGUAGE PYTHON
RUNTIME_VERSION = '3.12'
HANDLER = 'get_log_trigger'
AS
$$
def get_log_trigger(message: str) :
    return message.strip().split()[0].split(':')[0].split('=')[0].strip()
$$;


CREATE OR ALTER FUNCTION common.get_message(message STRING)
RETURNS STRING
LANGUAGE PYTHON
RUNTIME_VERSION = '3.12'
HANDLER = 'get_message'
AS
$$
def get_message(message: str) :
    log_trigger =  message.strip().split()[0].split(':')[0].split('=')[0].strip()
    return message.replace(log_trigger, '').strip()
$$;

CREATE OR ALTER FUNCTION common.is_valid_timestamp(event_timestamp TIMESTAMP)
RETURNS BOOLEAN
LANGUAGE SQL
AS
$$
    event_timestamp >= '2026-01-01'::TIMESTAMP OR event_timestamp <= CURRENT_TIMESTAMP()
$$;


CREATE OR ALTER function common.is_valid_process_name(process_name STRING)
RETURNS BOOLEAN
LANGUAGE SQL
AS
$$
    process_name IN ('Step_DataCache',
                      'Step_SPUtils',
                      'HiH_HiHealthDataInsertStore',
                      'Step_LSC',
                      'HiH_HiAppUtil',
                      'HiH_HiSyncUtil',
                      'Step_NotificationUtil',
                      'HiH_HiHealthBinder',
                      'HiH_ListenerManager',
                      'Step_ExtSDM',
                      'HiH_DataStatManager',
                      'Step_HGNH',
                      'Step_StandStepCounter',
                      'Step_FlushableStepDataCache',
                      'Step_ScreenUtil',
                      'Step_StandReportReceiver',
                      'HiH_HiBroadcastUtil',
                      'Step_StandStepDataManager',
                      'HiH_HiSyncControl')
$$;