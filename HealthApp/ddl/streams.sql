CREATE OR REPLACE STREAM raw.event_stream ON TABLE raw.raw_events append_only = TRUE;
