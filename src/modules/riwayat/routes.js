import { authState, initializeAuthState } from '../../shared/auth'
import HistoryDetailPage from './pages/HistoryDetailPage.vue'
import HistoryPage from './pages/HistoryPage.vue'

async function requireLogin(to) {
  try {
    await initializeAuthState()
  } catch (error) {
    console.error('Gagal memeriksa status login:', error)
    return {
      name: 'profile-login',
      query: { authCheckFailed: '1' },
    }
  }

  if (!authState.user) {
    return {
      name: 'profile-login',
      query: { redirect: to.fullPath },
    }
  }
}

export default [
  {
    path: '/riwayat',
    name: 'history-list',
    component: HistoryPage,
    beforeEnter: requireLogin,
  },
  {
    path: '/riwayat/:historyId',
    name: 'history-detail',
    component: HistoryDetailPage,
    beforeEnter: requireLogin,
  },
]
