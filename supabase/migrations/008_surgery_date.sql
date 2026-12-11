-- Surgery date, set by the care team at onboarding (optional). Run after 007.
ALTER TABLE patients ADD COLUMN IF NOT EXISTS surgery_date date;
