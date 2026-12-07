// Supabase connection. Both values are public by design: data is protected by row-level security (supabase/schema.sql).
// Leave them empty to run without accounts: profile and progress then stay on the device.
window.FV_CONFIG = {
  supabaseUrl: 'https://iwcghybiwghzltrowjnv.supabase.co',
  supabaseAnonKey: 'sb_publishable_p9LSvxbqL8nuvJZUddlszw_-oAMklB_',
  // Turn on once the sign-in e-mails carry the code ({{ .Token }}, SETUP.md step 4): shows a code field next to the link.
  emailCode: false
};
