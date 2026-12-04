-- Who entered a lab panel: the care team (via the care team page) or the patient.
ALTER TABLE labs ADD COLUMN IF NOT EXISTS source text NOT NULL DEFAULT 'care_team';
