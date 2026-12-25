import { createRouter, createWebHistory } from 'vue-router'

const routeModules = Object.values(
  import.meta.glob('./modules/**/routes.js', { eager: true }),
)
const routes = routeModules.flatMap((module) => module.default)

export const router = createRouter({
  history: createWebHistory(),
  routes,
})
