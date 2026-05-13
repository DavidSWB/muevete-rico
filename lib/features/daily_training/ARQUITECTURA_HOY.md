// ARQUITECTURA: Cálculo del Entrenamiento de Hoy
//
// El sistema calcula qué entrenamiento debe hacer el usuario hoy basándose en:
//
// 1. Plan Activo del Usuario
//    - Obtenido de: user.activePlanId
//    - Ejemplo: "plan_2d_fullbody"
//
// 2. Fecha de Inicio del Plan
//    - Obtenido de: user.planStartDate
//    - Usado para calcular cuántos entrenamientos se han completado
//
// 3. Entrenamientos Completados
//    - Obtenido de: user.completedWorkouts (lista de DateTime)
//    - Se usa: user.completedWorkouts.length % plan.daysPerWeek
//    - Esto da el índice del día actual en el template
//
// ═════════════════════════════════════════════════════════════════════════════
//
// FLUJO DE CÁLCULO:
//
// Paso 1: Obtener el usuario autenticado (UID)
//   uid = "user123"
//
// Paso 2: Cargar datos del usuario
//   user = {
//     id: "user123",
//     activePlanId: "plan_2d_fullbody",  ← Plan activo
//     planStartDate: 2024-05-01,
//     completedWorkouts: [
//       2024-05-01, 2024-05-02,          ← 2 entrenamientos completados
//       2024-05-03, 2024-05-04
//     ]
//   }
//
// Paso 3: Cargar el plan activo
//   plan = {
//     planId: "plan_2d_fullbody",
//     daysPerWeek: 2,
//     template: [
//       { day: 1, name: "Full Body A", exercises: [...] },
//       { day: 2, name: "Full Body B", exercises: [...] }
//     ]
//   }
//
// Paso 4: Calcular el índice del día actual
//   currentIndex = completedWorkouts.length % daysPerWeek
//   currentIndex = 4 % 2 = 0
//   → Hoy toca Full Body A (día 1)
//
// Paso 5: Retornar el PlanDay
//   return plan.template[0]  // Full Body A
//
// ═════════════════════════════════════════════════════════════════════════════
//
// EJEMPLO PRÁCTICO CON PLAN 3 DÍAS:
//
// Plan: "plan_3d_lower_upper_full"
//   - daysPerWeek: 3
//   - template:
//     [0] { day: 1, name: "Lower Body", exercises: [...] }
//     [1] { day: 2, name: "Upper Body", exercises: [...] }
//     [2] { day: 3, name: "Full Body", exercises: [...] }
//
// Escenario: Usuario completó 5 entrenamientos
//   completedWorkouts = [date1, date2, date3, date4, date5]
//   
//   currentIndex = 5 % 3 = 2
//   → Hoy toca: template[2] = "Full Body"
//
// ═════════════════════════════════════════════════════════════════════════════
//
// CASOS EDGE:
//
// • Usuario sin plan activo
//   activePlanId = null
//   → Retorna null (no hay entrenamiento disponible)
//
// • Plan sin template
//   template = []
//   → Retorna null
//
// • Índice fuera de rango (verificación)
//   currentIndex >= template.length
//   → Retorna null (protección adicional)
//
// ═════════════════════════════════════════════════════════════════════════════
//
// RUTAS DE NAVEGACIÓN:
//
// 1. ENTRENAMIENTO DE HOY
//    HomePage -> "Entrenamiento de hoy" (card)
//    ↓
//    GetTodayWorkoutUseCase.call(uid)
//    ↓
//    RoutinePage(workout: planDay)  ← Parámetro requerido
//
// 2. EXPLORACIÓN DE WORKOUTS
//    HomePage -> "Entrenamiento" (widget)
//    ↓
//    WorkoutsPage
//    ↓
//    Usuario selecciona plan → selecciona día
//    ↓
//    RoutinePage(workout: selectedDay)  ← Parámetro requerido
//
// ═════════════════════════════════════════════════════════════════════════════
//
// PROVIDERS DISPONIBLES:
//
// final todayWorkoutProvider = FutureProvider<PlanDay?>
//   - Obtiene el entrenamiento de hoy automáticamente
//   - Usado por HomePage
//
// final plansProvider = FutureProvider<List<Plan>>
//   - Obtiene todos los planes disponibles
//   - Usado por WorkoutsPage
//
// final exercisesProvider = FutureProvider.family<List<Exercise>, List<String>>
//   - Obtiene ejercicios dados sus IDs
//   - Usado por RoutinePage
//
// ═════════════════════════════════════════════════════════════════════════════
