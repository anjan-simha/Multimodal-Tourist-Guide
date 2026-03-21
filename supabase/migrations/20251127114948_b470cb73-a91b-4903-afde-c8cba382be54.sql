-- Create trigger to automatically create profile on user signup
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW 
  EXECUTE FUNCTION public.handle_new_user();

-- Insert missing profiles for existing users who don't have one
INSERT INTO public.profiles (user_id, home_address, travel_preferences, preferred_language)
SELECT 
  au.id,
  NULL,
  '{}'::jsonb,
  'en-US'
FROM auth.users au
LEFT JOIN public.profiles p ON au.id = p.user_id
WHERE p.user_id IS NULL;