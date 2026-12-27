import { getSupabaseClient } from '../../../shared/supabase'

export const PROFILE_AVATARS = [
  '🐼',
  '🦊',
  '🐸',
  '🐱',
  '🐰',
  '🐻',
  '🦄',
  '🐯',
  '🐨',
  '🐙',
]

export async function registerAccount({ nickname, email, password }) {
  const { data, error } = await getSupabaseClient().auth.signUp({
    email,
    password,
    options: {
      data: { nickname },
    },
  })

  if (error) {
    if (['user_already_exists', 'email_exists'].includes(error.code)) {
      throw new Error('Email sudah terdaftar, silakan masuk')
    }
    throw error
  }

  if (!data.session) {
    throw new Error('Pendaftaran belum bisa langsung masuk. Pastikan konfirmasi email nonaktif di Supabase.')
  }

  return data
}

export async function loginAccount({ email, password }) {
  const { data, error } = await getSupabaseClient().auth.signInWithPassword({
    email,
    password,
  })

  if (error) {
    if (['invalid_credentials', 'invalid_grant'].includes(error.code)) {
      throw new Error('Email atau password salah')
    }
    throw error
  }

  return data
}

export async function requestPasswordReset(email) {
  const redirectTo = new URL('/password-baru', window.location.origin).toString()
  const { error } = await getSupabaseClient().auth.resetPasswordForEmail(email, {
    redirectTo,
  })

  if (error) {
    throw error
  }
}

export async function updatePassword(password) {
  const { data, error } = await getSupabaseClient().auth.updateUser({ password })

  if (error) {
    throw error
  }

  return data
}

export async function getProfile(userId) {
  const { data, error } = await getSupabaseClient()
    .from('profiles')
    .select('id, nickname, avatar, kelas')
    .eq('id', userId)
    .single()

  if (error) {
    throw error
  }

  return data
}

export async function updateProfile(userId, { nickname, avatar, kelas }) {
  const { data, error } = await getSupabaseClient()
    .from('profiles')
    .update({ nickname, avatar, kelas })
    .eq('id', userId)
    .select('id, nickname, avatar, kelas')
    .single()

  if (error) {
    throw error
  }

  return data
}
