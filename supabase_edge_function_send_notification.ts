// ============================================
// SUPABASE EDGE FUNCTION: Send Push Notification
// Deploy this to Supabase Edge Functions
// ============================================

import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    // Get request body
    const { title, message, targetType } = await req.json()

    // Validate input
    if (!title || !message) {
      return new Response(
        JSON.stringify({ error: 'Title and message are required' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Initialize Supabase client
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    // Get FCM tokens based on target type
    let query = supabaseClient
      .from('fcm_tokens')
      .select('token, user_id, profiles!inner(user_type)')

    if (targetType === 'tailors') {
      query = query.eq('profiles.user_type', 'tailor')
    } else if (targetType === 'customers') {
      query = query.eq('profiles.user_type', 'customer')
    }

    const { data: tokens, error: tokensError } = await query

    if (tokensError) {
      throw tokensError
    }

    if (!tokens || tokens.length === 0) {
      return new Response(
        JSON.stringify({ 
          success: true, 
          sent_count: 0,
          message: 'No tokens found for target type' 
        }),
        { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Get Firebase Server Key from environment
    const firebaseServerKey = Deno.env.get('FIREBASE_SERVER_KEY')
    
    if (!firebaseServerKey) {
      throw new Error('Firebase Server Key not configured')
    }

    // Send notifications via Firebase Cloud Messaging
    const fcmUrl = 'https://fcm.googleapis.com/fcm/send'
    let successCount = 0
    let failureCount = 0

    for (const tokenData of tokens) {
      try {
        const response = await fetch(fcmUrl, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Authorization': `key=${firebaseServerKey}`,
          },
          body: JSON.stringify({
            to: tokenData.token,
            notification: {
              title: title,
              body: message,
              sound: 'default',
              badge: '1',
            },
            priority: 'high',
          }),
        })

        if (response.ok) {
          successCount++
        } else {
          failureCount++
          console.error(`Failed to send to token: ${tokenData.token}`)
        }
      } catch (error) {
        failureCount++
        console.error(`Error sending to token: ${error}`)
      }
    }

    // Log notification history
    const { data: authData } = await supabaseClient.auth.getUser(
      req.headers.get('Authorization')?.replace('Bearer ', '') ?? ''
    )

    await supabaseClient.from('notification_history').insert({
      title,
      message,
      target_type: targetType || 'all',
      sent_by: authData?.user?.id,
      success_count: successCount,
      failure_count: failureCount,
    })

    return new Response(
      JSON.stringify({
        success: true,
        sent_count: successCount,
        failed_count: failureCount,
        total_tokens: tokens.length,
      }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )

  } catch (error) {
    console.error('Error:', error)
    return new Response(
      JSON.stringify({ error: error.message }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )
  }
})
