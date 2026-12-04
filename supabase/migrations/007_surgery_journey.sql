-- Surgery journey (mastectomy and reconstruction).
-- Run after 006. Safe to run more than once.
-- The patient's decision priorities are NOT stored here: they stay on her phone.

ALTER TABLE patients ADD COLUMN IF NOT EXISTS care_path     text;  -- 'surgery' or empty (chemotherapy)
ALTER TABLE patients ADD COLUMN IF NOT EXISTS journey_stage text;  -- new, deciding, planned, recovering, later, beyond
ALTER TABLE patients ADD COLUMN IF NOT EXISTS recon_plan    text;  -- implant, diep, later, none, undecided

-- The app saves the patient's stage and plan through this function, so it can
-- change only those two columns of her own row.
CREATE OR REPLACE FUNCTION save_journey_profile(
  p_patient_id uuid, p_stage text, p_plan text)
RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF p_stage NOT IN ('new','deciding','planned','recovering','later','beyond') THEN
    RETURN false;
  END IF;
  IF p_plan IS NOT NULL AND p_plan <> ''
     AND p_plan NOT IN ('implant','diep','later','none','undecided') THEN
    RETURN false;
  END IF;
  UPDATE patients
     SET journey_stage = p_stage,
         recon_plan    = NULLIF(p_plan, '')
   WHERE id = p_patient_id;
  RETURN FOUND;
END;
$$;

REVOKE ALL ON FUNCTION save_journey_profile(uuid, text, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION save_journey_profile(uuid, text, text) TO anon, authenticated;
