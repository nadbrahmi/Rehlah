-- ── Rehlah · رحلة — Care team phone number ──────────────────────────────────
-- Run in Supabase SQL editor: https://app.supabase.com → SQL Editor
--
-- The "What to expect today" card always shows one fixed "Call your care team"
-- number. The hospital sets it when onboarding the patient.
-- Run this BEFORE using the new "Care team phone number" field on the
-- care-team onboarding page.

ALTER TABLE patients ADD COLUMN IF NOT EXISTS care_team_phone text;
