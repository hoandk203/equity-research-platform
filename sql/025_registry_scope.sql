-- 025: ETL facade scope from the security registry instead of a literal pilot list.
--
-- 009/021 enforced the pilot scope with literals (FPT, HPG, VNM). Widening the dataset to the ten
-- MVP companies would otherwise mean editing a list in three procedures every time. The scope is now
-- "a HOSE security registered by the schema owner": ERP_ETL has no privilege on COMPANIES/SECURITIES,
-- so it still cannot widen its own scope, and an unregistered symbol is rejected with the same error
-- codes as before (-20301 artifact source, -20302 calculation, -20303 market staging).
-- Only the package body changes; the specification and grants of 021 stay valid. Idempotent.

CREATE OR REPLACE PACKAGE BODY pkg_etl_api AS
  FUNCTION registered(p_symbol VARCHAR2) RETURN BOOLEAN IS
    v_count NUMBER;
  BEGIN
    IF p_symbol IS NULL OR NOT REGEXP_LIKE(p_symbol, '^[A-Z0-9]{3}$', 'c') THEN RETURN FALSE; END IF;
    SELECT COUNT(*) INTO v_count FROM securities WHERE symbol = p_symbol AND exchange_code = 'HOSE';
    RETURN v_count = 1;
  END;

  PROCEDURE register_artifact(p_source_code VARCHAR2,p_source_name VARCHAR2,p_kind VARCHAR2,p_hash VARCHAR2,
    p_path VARCHAR2,p_url VARCHAR2,p_collected_at TIMESTAMP WITH TIME ZONE,p_note VARCHAR2,p_artifact_id OUT NUMBER) IS
  BEGIN
    IF p_source_code IS NULL OR p_kind IS NULL OR
      NOT ((p_source_code IN ('CAFEF', 'VNDIRECT') AND p_kind = 'JSON') OR
           (p_source_code IN ('PILOT_REVIEW', 'EXPANSION_REVIEW') AND p_kind = 'CSV') OR
           (p_kind = 'PDF' AND REGEXP_LIKE(p_source_code, '^[A-Z0-9]{3}_IR$', 'c')
             AND registered(SUBSTR(p_source_code, 1, 3)))) THEN
      raise_application_error(-20301,'Source/kind is outside the accepted registry');
    END IF;
    pkg_financial_import.register_artifact(p_source_code,p_source_name,p_kind,p_hash,p_path,p_url,p_collected_at,p_note,p_artifact_id);
  END;
  PROCEDURE create_batch(p_key VARCHAR2,p_contract VARCHAR2,p_mapping VARCHAR2,p_batch_id OUT NUMBER) IS
  BEGIN pkg_financial_import.create_batch(p_key,p_contract,p_mapping,p_batch_id);END;
  PROCEDURE stage_fact(p_batch_id NUMBER,p_row_no NUMBER,p_symbol VARCHAR2,p_year VARCHAR2,
    p_item VARCHAR2,p_value VARCHAR2,p_artifact_id NUMBER,p_payload CLOB) IS
  BEGIN pkg_financial_import.stage_fact(p_batch_id,p_row_no,p_symbol,p_year,p_item,p_value,p_artifact_id,p_payload);END;
  PROCEDURE seal_batch(p_batch_id NUMBER) IS
  BEGIN pkg_financial_import.seal_batch(p_batch_id);END;
  PROCEDURE process_batch(p_batch_id NUMBER) IS
  BEGIN pkg_financial_import.process_batch(p_batch_id);END;
  PROCEDURE calculate_current(p_run_key VARCHAR2,p_symbol VARCHAR2,p_year NUMBER,p_scope VARCHAR2,p_run_id OUT NUMBER) IS
    v_company NUMBER;
  BEGIN
    IF NOT registered(p_symbol) OR p_year IS NULL OR p_year NOT BETWEEN 2023 AND 2025
      OR p_year<>TRUNC(p_year) OR p_scope IS NULL OR p_scope<>'CONSOLIDATED' THEN
      raise_application_error(-20302,'Calculation arguments are outside the registered scope');
    END IF;
    SELECT company_id INTO v_company FROM securities WHERE symbol=p_symbol AND exchange_code='HOSE';
    pkg_metric_calculation.calculate_current(p_run_key,v_company,p_year,p_scope,p_run_id);
  END;
  PROCEDURE create_market_batch(p_key VARCHAR2, p_mapping VARCHAR2, p_batch_id OUT NUMBER) IS
  BEGIN pkg_market_import.create_batch(p_key, p_mapping, p_batch_id); END;
  PROCEDURE stage_market_row(p_batch_id NUMBER, p_row_no NUMBER, p_kind VARCHAR2, p_symbol VARCHAR2,
    p_key VARCHAR2, p_artifact_id NUMBER, p_payload CLOB) IS
  BEGIN
    IF NOT registered(p_symbol) THEN
      raise_application_error(-20303, 'Symbol is not a registered HOSE security');
    END IF;
    pkg_market_import.stage_row(p_batch_id, p_row_no, p_kind, p_symbol, p_key, p_artifact_id, p_payload);
  END;
  PROCEDURE seal_market_batch(p_batch_id NUMBER) IS
  BEGIN pkg_market_import.seal_batch(p_batch_id); END;
  PROCEDURE process_market_batch(p_batch_id NUMBER) IS
  BEGIN pkg_market_import.process_batch(p_batch_id); END;
END;
/
