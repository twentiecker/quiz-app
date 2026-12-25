import HomePage from './pages/HomePage.vue'
import SubjectPackagesPage from './pages/SubjectPackagesPage.vue'
import PackageComingSoonPage from './pages/PackageComingSoonPage.vue'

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
  {
    path: '/mata-pelajaran/:subjectId/paket/:packageId',
    name: 'catalog-package-coming-soon',
    component: PackageComingSoonPage,
  },
]
