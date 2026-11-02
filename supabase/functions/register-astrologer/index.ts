// Supabase Edge Function: register-astrologer
// Dual-Auth Registration: Firebase Auth + Supabase Auth + Profiles + Astrologers

import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.39.8';
import admin from 'npm:firebase-admin@12.7.0';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

// 1. Initialize Firebase Admin SDK (Singleton)
function getFirebaseAdmin() {
  if (admin.apps.length > 0) {
    return admin.app();
  }

  const serviceAccountJson = Deno.env.get('FIREBASE_SERVICE_ACCOUNT');
  if (serviceAccountJson) {
    const creds = JSON.parse(serviceAccountJson);
    return admin.initializeApp({
      credential: admin.credential.cert(creds),
    });
  }

  const projectId = Deno.env.get('FIREBASE_PROJECT_ID') || 'omastro-42ea9';
  const clientEmail = Deno.env.get('FIREBASE_CLIENT_EMAIL');
  const privateKey = Deno.env.get('FIREBASE_PRIVATE_KEY')?.replace(/\\n/g, '\n');

  if (!clientEmail || !privateKey) {
    throw new Error('Firebase service account credentials missing in environment.');
  }

  return admin.initializeApp({
    credential: admin.credential.cert({
      projectId,
      clientEmail,
      privateKey,
    }),
  });
}

// 2. Main Handler
serve(async (req: Request) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  let firebaseUidToDelete: string | null = null;

  try {
    const { email, password, name } = await req.json();

    if (!email || !password) {
      return new Response(
        JSON.stringify({ error: 'Email and password are required.' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      );
    }

    if (password.length < 6) {
      return new Response(
        JSON.stringify({ error: 'Password must be at least 6 characters long.' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      );
    }

    const cleanEmail = email.trim().toLowerCase();
    const displayName = (name && name.trim().length > 0) ? name.trim() : cleanEmail.split('@')[0];

    // Initialize Supabase Admin Client
    const supabaseUrl = Deno.env.get('SUPABASE_URL') || '';
    const supabaseServiceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') || '';
    if (!supabaseUrl || !supabaseServiceRoleKey) {
      throw new Error('SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY must be set in environment.');
    }

    const supabaseAdmin = createClient(supabaseUrl, supabaseServiceRoleKey, {
      auth: { autoRefreshToken: false, persistSession: false },
    });

    // Step 1: Create user in Firebase Auth
    const fbApp = getFirebaseAdmin();
    const fbAuth = admin.auth(fbApp);

    let firebaseUser;
    try {
      firebaseUser = await fbAuth.createUser({
        email: cleanEmail,
        password: password,
        displayName: displayName,
      });
      firebaseUidToDelete = firebaseUser.uid;
    } catch (fbErr: any) {
      return new Response(
        JSON.stringify({ error: `Firebase Auth error: ${fbErr.message || fbErr}` }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      );
    }

    // Step 2: Create user in Supabase Auth (Admin API auto-confirms email)
    const { data: supaAuthData, error: supaAuthError } = await supabaseAdmin.auth.admin.createUser({
      email: cleanEmail,
      password: password,
      email_confirm: true,
      user_metadata: {
        full_name: displayName,
        role: 'astrologer',
      },
    });

    if (supaAuthError) {
      // Rollback Firebase user
      if (firebaseUidToDelete) {
        await fbAuth.deleteUser(firebaseUidToDelete).catch(() => {});
      }
      return new Response(
        JSON.stringify({ error: `Supabase Auth error: ${supaAuthError.message}` }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      );
    }

    const userId = supaAuthData.user.id;

    // Step 3: Insert into public.profiles
    const { error: profileError } = await supabaseAdmin.from('profiles').upsert({
      id: userId,
      email: cleanEmail,
      full_name: displayName,
      updated_at: new Date().toISOString(),
    });

    if (profileError) {
      throw new Error(`Profile creation failed: ${profileError.message}`);
    }

    // Step 4: Insert Zero-State seed record in public.astrologers
    // Empty bio and 0 rates trigger in-app onboarding!
    const { error: astroError } = await supabaseAdmin.from('astrologers').upsert({
      id: userId,
      email: cleanEmail,
      firebase_uid: firebaseUser.uid,
      name: displayName,
      bio: '',
      experience_years: 0,
      languages: [],
      skills: [],
      categories: [],
      chat_rate: 0.0,
      call_rate: 0.0,
      video_rate: 0.0,
      price_per_minute: 0.0,
      rating: 5.0,
      reviews_count: 0,
      total_minutes_consulted: 0,
      is_online: false,
    });

    if (astroError) {
      throw new Error(`Astrologer table insert failed: ${astroError.message}`);
    }

    return new Response(
      JSON.stringify({
        success: true,
        message: 'Astrologer successfully registered in Firebase and Supabase!',
        data: {
          astrologerId: userId,
          firebaseUid: firebaseUser.uid,
          email: cleanEmail,
          name: displayName,
        },
      }),
      { status: 201, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    );
  } catch (err: any) {
    console.error('[register-astrologer] Error:', err);

    // Rollback Firebase user if needed
    if (firebaseUidToDelete) {
      try {
        const fbApp = getFirebaseAdmin();
        await admin.auth(fbApp).deleteUser(firebaseUidToDelete);
      } catch (_) {}
    }

    return new Response(
      JSON.stringify({ error: err.message || 'Internal server error' }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    );
  }
});
