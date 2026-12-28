import { reactive, readonly } from 'vue'
import { getSupabaseClient } from './supabase'

const state = reactive({
  user: null,
  profile: null,
  loading: true,
  error: null,
})

export const authState = readonly(state)

let initializationPromise
let authSubscription
let sessionSequence = 0

async function applySession(session) {
  const sequence = ++sessionSequence
  const nextUser = session?.user ?? null
  const sameUser = state.user?.id === nextUser?.id
  state.error = null

  if (!nextUser) {
    state.user = null
    state.profile = null
    state.loading = false
    return
  }

  state.user = nextUser
  if (!sameUser) {
    state.profile = null
    state.loading = true
  } else {
    state.loading = false
  }

  try {
    const { data, error } = await getSupabaseClient()
      .from('profiles')
      .select('id, nickname, avatar, kelas, leaderboard_opt_in')
      .eq('id', nextUser.id)
      .maybeSingle()

    if (error) {
      throw error
    }

    if (sequence === sessionSequence) {
      state.profile = data
    }
  } catch (error) {
    if (sequence === sessionSequence) {
      state.error = error
      throw error
    }
  } finally {
    if (sequence === sessionSequence) {
      state.loading = false
    }
  }
}

export async function initializeAuthState() {
  try {
    const client = getSupabaseClient()

    if (!authSubscription) {
      const { data } = client.auth.onAuthStateChange((_event, session) => {
        void Promise.resolve()
          .then(() => applySession(session))
          .catch((error) => {
            state.loading = false
            state.error = error
            console.error('Gagal memperbarui status login:', error)
          })
      })
      authSubscription = data.subscription
    }

    if (!initializationPromise) {
      initializationPromise = client.auth.getSession()
        .then(async ({ data, error }) => {
          if (error) {
            throw error
          }
          await applySession(data.session)
        })
        .catch((error) => {
          state.loading = false
          state.error = error
          initializationPromise = null
          throw error
        })
    }

    return await initializationPromise
  } catch (error) {
    state.loading = false
    state.error = error
    throw error
  }
}

export async function refreshAuthState() {
  await initializeAuthState()
  const { data, error } = await getSupabaseClient().auth.getSession()

  if (error) {
    throw error
  }

  await applySession(data.session)
}

export async function refreshProfile() {
  if (!state.user) {
    state.profile = null
    return
  }

  const { data, error } = await getSupabaseClient()
    .from('profiles')
    .select('id, nickname, avatar, kelas, leaderboard_opt_in')
    .eq('id', state.user.id)
    .maybeSingle()

  if (error) {
    throw error
  }

  state.profile = data
}

export async function signOut() {
  const { error } = await getSupabaseClient().auth.signOut()

  if (error) {
    throw error
  }

  state.user = null
  state.profile = null
}
