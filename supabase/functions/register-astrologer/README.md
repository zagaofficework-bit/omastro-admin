# OmAstro: Astrologer Registration Edge Function

This Supabase Edge Function creates astrologers simultaneously in **Firebase Auth** and **Supabase (Auth + Profiles + Astrologers)** with zero-state onboarding flags.

---

## 1. Required Secrets in Supabase

Run the following commands using the [Supabase CLI](https://supabase.com/docs/guides/cli):

```bash
# 1. Link to your OmAstro Supabase project
supabase link --project-ref ptuzewebbzvxlibtrvth

# 2. Set your Firebase service credentials
supabase secrets set FIREBASE_PROJECT_ID="omastro-42ea9"
supabase secrets set FIREBASE_CLIENT_EMAIL="your_service_account@omastro-42ea9.iam.gserviceaccount.com"
supabase secrets set FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n..."

# (SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are already provided automatically by Supabase)
```

Alternatively, you can provide the full JSON file directly:
```bash
supabase secrets set FIREBASE_SERVICE_ACCOUNT='{"type":"service_account",...}'
```

---

## 2. Deploying the Function

Deploy the function to your live Supabase project:

```bash
supabase functions deploy register-astrologer --no-verify-jwt
```

---

## 3. Testing the Endpoint via cURL

```bash
curl -i --location --request POST 'https://ptuzewebbzvxlibtrvth.supabase.co/functions/v1/register-astrologer' \
  --header 'Content-Type: application/json' \
  --data '{
    "name": "Acharya Raman",
    "email": "raman.astrologer@omastro.com",
    "password": "Password123!"
  }'
```
