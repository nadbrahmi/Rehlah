-- Journey modules: stage, hospital, specialist directory, follow-up calendar.
-- Run in the Supabase SQL Editor. Safe to run more than once.

-- 1. Patient: stage and hospital (both optional; set by the hospital at onboarding)
ALTER TABLE patients ADD COLUMN IF NOT EXISTS treatment_phase text;
ALTER TABLE patients ADD COLUMN IF NOT EXISTS hospital_name   text;

-- 2. Specialists listed by a hospital.
-- Public read of active rows. No insert, update or delete for the app:
-- rows are added in the Supabase Table Editor until staff accounts exist.
CREATE TABLE IF NOT EXISTS specialists (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  hospital_name text    NOT NULL,
  name          text    NOT NULL,
  specialty     text    NOT NULL,
  procedures    text[]  NOT NULL DEFAULT '{}',
  languages     text[]  NOT NULL DEFAULT '{}',
  phone         text,
  notes         text,
  active        boolean NOT NULL DEFAULT true,
  created_at    timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE specialists ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "specialists_read_active" ON specialists;
CREATE POLICY "specialists_read_active" ON specialists
  FOR SELECT USING (active);

-- 3. Follow-up calendar (scans, blood tests, visits after treatment).
-- Row level security is on with NO policies, so the app cannot read or change
-- the table directly. It uses the two functions below, which need the
-- patient's own id.
CREATE TABLE IF NOT EXISTS follow_up_checks (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  patient_id uuid NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
  kind       text NOT NULL,
  due_date   date NOT NULL,
  done       boolean NOT NULL DEFAULT false,
  notes      text,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS follow_up_checks_patient_idx
  ON follow_up_checks (patient_id, due_date);
ALTER TABLE follow_up_checks ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION get_follow_ups(p_patient_id uuid)
RETURNS SETOF follow_up_checks
LANGUAGE sql SECURITY DEFINER SET search_path = public AS $$
  SELECT * FROM follow_up_checks
  WHERE patient_id = p_patient_id
  ORDER BY due_date;
$$;

CREATE OR REPLACE FUNCTION set_follow_up_done(
  p_id uuid, p_patient_id uuid, p_done boolean)
RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  UPDATE follow_up_checks SET done = p_done
  WHERE id = p_id AND patient_id = p_patient_id;
  RETURN FOUND;
END;
$$;

REVOKE ALL ON FUNCTION get_follow_ups(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION set_follow_up_done(uuid, uuid, boolean) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION get_follow_ups(uuid) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION set_follow_up_done(uuid, uuid, boolean) TO anon, authenticated;
