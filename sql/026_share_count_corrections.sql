-- 026: year-end share-count corrections against the reviewed balance sheet.
--
-- Expansion to ten companies found four year-end counts where the market-data provider (VNDirect)
-- differs from share capital / par of the audited consolidated balance sheet (no treasury shares):
-- GAS 2023 (-153 shares, provider rounded), VHC 2024, GAS 2025, REE 2025. The audited statement controls
-- the year-end count, as for capital_facts; the provider value and the reason are kept on the row.
--
-- New installs get the columns and constraints from 020 and this file is a no-op. Existing schemas run
-- this file BEFORE re-creating the packages of 021 (whose share_group writes the new columns), then 025.
-- Idempotent.

BEGIN
  EXECUTE IMMEDIATE 'ALTER TABLE share_counts ADD (provider_shares NUMBER(19))';
EXCEPTION WHEN OTHERS THEN IF SQLCODE <> -1430 THEN RAISE; END IF;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'ALTER TABLE share_counts ADD (correction_reason VARCHAR2(1000 CHAR))';
EXCEPTION WHEN OTHERS THEN IF SQLCODE <> -1430 THEN RAISE; END IF;
END;
/
DECLARE
  v_text VARCHAR2(4000);
BEGIN
  -- ALL_ + CURRENT_SCHEMA: correct both for the owner and for SYSDBA with ALTER SESSION SET CURRENT_SCHEMA.
  SELECT search_condition_vc INTO v_text FROM all_constraints
   WHERE owner = SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA') AND table_name = 'SHARE_COUNTS' AND constraint_name = 'SHARE_COUNTS_C3';
  IF INSTR(v_text, 'CORRECTED_BS') = 0 THEN
    EXECUTE IMMEDIATE 'ALTER TABLE share_counts DROP CONSTRAINT share_counts_c3';
    EXECUTE IMMEDIATE q'[ALTER TABLE share_counts ADD CONSTRAINT share_counts_c3
      CHECK (reconciliation_status IN ('MATCHED_BS','CORRECTED_BS','NOT_YEAR_END','UNCHECKED'))]';
  END IF;
END;
/
BEGIN
  EXECUTE IMMEDIATE q'[ALTER TABLE share_counts ADD CONSTRAINT share_counts_c4
    CHECK ((reconciliation_status <> 'CORRECTED_BS' AND provider_shares IS NULL AND correction_reason IS NULL)
      OR (reconciliation_status = 'CORRECTED_BS' AND provider_shares > 0 AND provider_shares <> shares_outstanding
          AND correction_reason IS NOT NULL))]';
EXCEPTION WHEN OTHERS THEN IF SQLCODE NOT IN (-2264, -2275) THEN RAISE; END IF;
END;
/
COMMENT ON COLUMN share_counts.reconciliation_status IS 'MATCHED_BS: số cuối năm = vốn cổ phần ÷ mệnh giá (đã kiểm khi nhập); CORRECTED_BS: số nhà cung cấp lệch, đã thay bằng số suy ra từ BCĐKT kiểm toán';
COMMENT ON COLUMN share_counts.provider_shares IS 'Số của nhà cung cấp khi bị hiệu chỉnh (NULL nếu không hiệu chỉnh)';
COMMENT ON COLUMN share_counts.correction_reason IS 'Lý do và bằng chứng hiệu chỉnh số cổ phiếu cuối năm';
-- ALTER TABLE invalidates the immutability trigger and v_share_counts; recompile what is invalid.
BEGIN
  DBMS_UTILITY.COMPILE_SCHEMA(schema => SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA'), compile_all => FALSE);
END;
/
