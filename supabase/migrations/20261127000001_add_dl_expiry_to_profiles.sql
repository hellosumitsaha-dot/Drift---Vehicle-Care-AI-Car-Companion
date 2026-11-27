ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS dl_expiry_date DATE;
