import QuizPage from './pages/QuizPage.vue'

export default [
  {
    path: '/quiz/:packageId',
    name: 'quiz-session',
    component: QuizPage,
  },
]
