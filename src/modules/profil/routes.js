import { authState, initializeAuthState } from '../../shared/auth'
import ForgotPasswordPage from './pages/ForgotPasswordPage.vue'
import LoginPage from './pages/LoginPage.vue'
import NewPasswordPage from './pages/NewPasswordPage.vue'
import ProfilePage from './pages/ProfilePage.vue'
import RegisterPage from './pages/RegisterPage.vue'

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
    path: '/daftar',
    name: 'profile-register',
    component: RegisterPage,
  },
  {
    path: '/masuk',
    name: 'profile-login',
    component: LoginPage,
  },
  {
    path: '/lupa-password',
    name: 'profile-forgot-password',
    component: ForgotPasswordPage,
  },
  {
    path: '/password-baru',
    name: 'profile-new-password',
    component: NewPasswordPage,
  },
  {
    path: '/profil',
    name: 'profile-home',
    component: ProfilePage,
    beforeEnter: requireLogin,
  },
]
