-- Replacing OpenBao (its unseal key was lost): which pepper each stored number hash is under.
-- 1: the old one; rows move to 2 when the number is seen again (sign-in, ConfirmNumber).
ALTER TABLE accounts ADD COLUMN IF NOT EXISTS phone_pepper smallint NOT NULL DEFAULT 1;
