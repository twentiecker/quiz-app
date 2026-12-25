import HomePage from './pages/HomePage.vue'
import SubjectPackagesPage from './pages/SubjectPackagesPage.vue'

export default [
  {
    path: '/',
    name: 'catalog-home',
    component: HomePage,
  },
  {
    path: '/mata-pelajaran/:subjectId',
    name: 'catalog-subject-packages',
    component: SubjectPackagesPage,
  },
]
