## 🏗️ DECISIONES ARQUITECTÓNICAS FINALES

### Proyecto: Migración de Entrenamientos Hardcodeados a Firestore
**Estado:** ✅ COMPLETADO  
**Fecha:** Mayo 2026  
**Arquitectura:** Clean Architecture + Riverpod

---

## 📋 ESTRUCTURA FINAL DEL PROYECTO

```
lib/
├── domain/
│   ├── entities/
│   │   ├── plan.dart              (Plan general del usuario)
│   │   ├── plan_day.dart          (Día individual dentro de un plan)
│   │   ├── user.dart              (Contiene activePlanId y completedWorkouts)
│   │   ├── exercise_ref.dart      (Referencia a ejercicio en un plan)
│   │   └── exercise.dart          (Ejercicio completo con detalles)
│   └── repositories/
│       ├── plan_repository.dart   (Abstract)
│       ├── user_repository.dart   (Abstract)
│       └── exercise_repository.dart (Abstract)
│
├── infrastructure/
│   └── repositories/
│       ├── firebase_plan_repository.dart      (getAllPlans(), getPlan())
│       ├── firebase_user_repository.dart      (getUser(), updateCompletedWorkouts())
│       └── firebase_exercise_repository.dart  (getExercises())
│
├── features/
│   ├── daily_training/
│   │   ├── application/
│   │   │   └── training_providers.dart
│   │   │       ├── plansProvider               (FutureProvider<List<Plan>>)
│   │   │       ├── todayWorkoutProvider       (FutureProvider<PlanDay?>)
│   │   │       ├── exercisesProvider          (FutureProvider.family<...>)
│   │   │       ├── getTodayWorkoutUseCaseProvider
│   │   │       └── [repositorio providers]
│   │   │
│   │   ├── domain/
│   │   │   └── usecases/
│   │   │       └── get_today_workout.dart
│   │   │           (Calcula índice actual: completedWorkouts.len % daysPerWeek)
│   │   │
│   │   └── presentation/
│   │       └── pages/
│   │           └── routine_page.dart
│   │               (Recibe: PlanDay workout [PARÁMETRO REQUERIDO])
│   │
│   ├── workouts/
│   │   └── presentation/
│   │       └── pages/
│   │           └── workouts_page.dart
│   │               (Exploración: lista de planes + selección de día)
│   │
│   └── home/
│       ├── pages/
│       │   └── home_page.dart
│       │       (Orquestación de flujos)
│       │
│       └── widgets/
│           └── navigation_container.dart
│               (5 tabs: Home | Workouts | Progress | Profile | Pauses)
```

---

## 🔄 FLUJOS DE NAVEGACIÓN DEFINIDOS

### Flujo 1: ENTRENAMIENTO DE HOY (HU-13)

```
HomePage
  ↓
"Entrenamiento de hoy" Card (MyTodayActivityCard)
  ↓
_onActivityTap(context, ref, profile, todayWorkout)
  ├─ Si no autenticado → sin op
  ├─ Si nivel="sin_diagnostico" → QuestionPage
  └─ Si workout!=null → RoutinePage(workout: todayWorkout)
        ↓
        RoutinePage recibe PlanDay calculado por:
          1. User.activePlanId (e.g., "plan_2d_fullbody")
          2. User.completedWorkouts.length (e.g., 4)
          3. Plan.daysPerWeek (e.g., 2)
          4. Index = 4 % 2 = 0 → template[0]
```

### Flujo 2: EXPLORACIÓN DE WORKOUTS (Manual Selection)

```
HomePage
  ↓
MyCategoryCard(type: CategoryType.workout)
  ↓
_openWorkouts(context, ref, profile)
  ├─ Si no autenticado → sin op
  ├─ Si nivel="sin_diagnostico" → QuestionPage
  └─ Si todo ok → WorkoutsPage()
        ↓
        WorkoutsPage
          └─ plansProvider.watch()
              ├─ loading: CircularProgressIndicator
              ├─ error: ErrorWidget
              └─ data: List<_PlanCard>
                  ↓ (Usuario toca plan)
                  _PlanCard expand
                    ↓
                    _DayButton list
                      ↓ (Usuario selecciona día)
                      _navigateToRoutine(context, selectedDay)
                        ↓
                        RoutinePage(workout: selectedDay)
```

---

## 🎯 DECISIONES CLAVE DE ARQUITECTURA

### 1. **RoutinePage RECIBE PlanDay COMO PARÁMETRO REQUERIDO**

✅ **Ventajas:**
- No acoplada a ningún provider específico
- Reutilizable desde cualquier contexto
- Testeable en aislamiento
- Agnóstica al origen (hoy vs. exploración)

❌ **Desventajas:**
- El caller es responsable de obtener el PlanDay correcto

🎯 **Decisión:** Claridad y reutilización > Automatización

```dart
// ✅ ANTES (Acoplado)
class RoutinePage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workout = ref.watch(todayWorkoutProvider); // Hardcodeado
  }
}

// ✅ DESPUÉS (Desacoplado)
class RoutinePage extends ConsumerStatefulWidget {
  const RoutinePage({required this.workout}); // Parámetro explícito
  final PlanDay workout;
}
```

---

### 2. **SEPARACIÓN DE RESPONSABILIDADES**

| Componente | Responsabilidad |
|---|---|
| **HomePage** | Orquestación de flujos y rutas |
| **WorkoutsPage** | UI para exploración de planes |
| **RoutinePage** | Ejecución del entrenamiento (agnóstica) |
| **GetTodayWorkoutUseCase** | Lógica de cálculo: `index % daysPerWeek` |
| **Providers (Riverpod)** | Obtención y manejo de estado |
| **Repositories** | Acceso a Firestore |

---

### 3. **PROVIDER LAYER (Riverpod)**

```dart
// Singletons de repositorio
final userRepositoryProvider = Provider<UserRepository>
final planRepositoryProvider = Provider<PlanRepository>
final exerciseRepositoryProvider = Provider<ExerciseRepository>

// UseCase
final getTodayWorkoutUseCaseProvider = Provider<GetTodayWorkoutUseCase>

// Data Providers
final plansProvider = FutureProvider<List<Plan>>
  // Todos los planes disponibles desde Firestore
  
final todayWorkoutProvider = FutureProvider<PlanDay?>
  // Entrenamiento calculado para hoy
  // Depende de: authUidProvider, userRepository, planRepository
  
final exercisesProvider = FutureProvider.family<List<Exercise>, List<String>>
  // Ejercicios específicos por IDs (utilizado en RoutinePage)
```

---

### 4. **ESTRUCTURA DE DATOS EN FIRESTORE**

#### Colección: `plans`
```json
{
  "planId": "plan_2d_fullbody",
  "name": {
    "es": "Full Body 2 días",
    "en": "2-Day Full Body"
  },
  "daysPerWeek": 2,
  "description": {
    "es": "Entrenamientos de cuerpo completo dos veces por semana.",
    "en": "Full body workouts twice a week."
  },
  "template": [
    {
      "day": 1,
      "name": { "es": "Full Body A", "en": "Full Body A" },
      "exercises": [
        { "exerciseId": "atg-split-squat", "type": "compound" },
        { "exerciseId": "jefferson-curl", "type": "flexibility" },
        { "exerciseId": "deep-push-ups", "type": "compound" },
        { "exerciseId": "bw-rows", "type": "compound" },
        { "exerciseId": "single-leg-calf-raise", "type": "accessory" }
      ]
    },
    {
      "day": 2,
      "name": { "es": "Full Body B", "en": "Full Body B" },
      "exercises": [
        { "exerciseId": "deep-squat", "type": "compound" },
        { "exerciseId": "jefferson-curl", "type": "flexibility" },
        { "exerciseId": "deep-push-ups", "type": "compound" },
        { "exerciseId": "bw-rows", "type": "compound" },
        { "exerciseId": "tib-raise", "type": "accessory" }
      ]
    }
  ]
}
```

#### Colección: `usuarios`
```json
{
  "uid": "user123",
  "activePlanId": "plan_2d_fullbody",
  "planStartDate": "2024-05-01",
  "completedWorkouts": [
    "2024-05-01",
    "2024-05-02",
    "2024-05-03",
    "2024-05-04"
  ]
}
```

---

## 🧮 CÁLCULO DEL ENTRENAMIENTO DE HOY

```dart
Future<PlanDay?> getTodayWorkout(String uid) async {
  // Paso 1: Obtener usuario
  final user = await userRepo.getUser(uid);
  if (user == null || user.activePlanId == null) return null;

  // Paso 2: Obtener plan activo
  final plan = await planRepo.getPlan(user.activePlanId!);
  if (plan == null || plan.template.isEmpty) return null;

  // Paso 3: Calcular índice actual
  // completedWorkouts = [date1, date2, date3, date4]  (4 entrenamientos)
  // daysPerWeek = 2
  // currentIndex = 4 % 2 = 0
  final currentIndex = user.completedWorkouts.length % plan.daysPerWeek;

  // Paso 4: Validación
  if (currentIndex >= plan.template.length) return null;

  // Paso 5: Retornar el día actual
  return plan.template[currentIndex];
}
```

---

## ✅ CHECKLIST DE VALIDACIÓN

- [x] **PlanRepository.getAllPlans()** implementado en FirebasePlanRepository
- [x] **plansProvider** creado y functional en training_providers.dart
- [x] **WorkoutsPage** creada con UI para exploración
- [x] **RoutinePage** acepta `PlanDay workout` como parámetro requerido
- [x] **HomePage._onActivityTap()** navega a RoutinePage con todayWorkout
- [x] **HomePage._openWorkouts()** navega a WorkoutsPage
- [x] **NavigationContainer** incluye WorkoutsPage en índice 1
- [x] **No hay hardcodeos de entrenamientos** en UI
- [x] **Separación de responsabilidades** clara en todos los niveles
- [x] **Flujos testeables** en aislamiento
- [x] **Navegación correcta** en ambos flujos (hoy vs. exploración)
- [x] **Providers bien configurados** sin ciclos de dependencia

---

## 📈 ESCALABILIDAD FUTURA

### 1. **Múltiples Planes Activos por Usuario**
```dart
// User entity: activePlanIds: {'main': 'plan_2d', 'secondary': 'plan_pauses'}
// Provider: activePlansProvider: Map<String, Plan>
```

### 2. **Filtrado de Planes**
```dart
final filteredPlansProvider = FutureProvider.family<List<Plan>, int>((ref, daysPerWeek) {
  final plans = ref.watch(plansProvider).valueOrNull ?? [];
  return plans.where((p) => p.daysPerWeek == daysPerWeek).toList();
});
```

### 3. **Nueva Colección: Workouts (Sesiones Completadas)**
```
collection('workouts') {
  uid: string
  planId: string
  dayIndex: number
  completedAt: timestamp
  duration: number
  exercises: [{ id, reps, sets, completed }]
}
```

### 4. **Estadísticas y Analytics**
```dart
final workoutStatsProvider = FutureProvider<WorkoutStats>((ref) {
  // Total workouts this week/month
  // Exercises completed
  // Duration tracking
});
```

### 5. **Sincronización Offline**
```dart
// Usar drift/hive para caché local
final offlinePlansProvider = StateNotifierProvider<PlansNotifier, AsyncValue<List<Plan>>>
```

---

## 🚀 CÓMO USAR ESTA ARQUITECTURA

### Para Developer: Agregar Nuevo Plan
1. Agregar documento a `firestore/plans.json`
2. Subir con `firebase/subirNuevo.js`
3. ¡Automáticamente disponible en WorkoutsPage!

### Para Developer: Cambiar Plan Activo del Usuario
```dart
// En profile_page.dart o similar
final selectedPlan = plans[i];
await userRepository.updateUser(uid, activePlanId: selectedPlan.planId);
// ✅ todayWorkoutProvider se recalcula automáticamente
```

### Para Developer: Testear Entrenamientos
```dart
// Test unitario
test('GetTodayWorkoutUseCase calcula índice correcto', () {
  final plan = Plan(daysPerWeek: 2, template: [day1, day2]);
  final user = User(completedWorkouts: [d1, d2, d3, d4]);
  // currentIndex = 4 % 2 = 0
  expect(useCase.call(user, plan), day1);
});
```

---

## 📝 RESUMEN DE CAMBIOS PRINCIPALES

| Archivo | Cambio | Razón |
|---|---|---|
| `training_providers.dart` | ➕ `plansProvider` | Cargar todos los planes desde Firestore |
| `routine_page.dart` | 🔄 Acepta `PlanDay workout` | Desacoplamiento de RoutinePage |
| `home_page.dart` | 🔄 Flujos separados | Claridad entre "hoy" vs "exploración" |
| `workouts_page.dart` | ➕ NUEVA | Exploración manual de planes |
| `navigation_container.dart` | ➕ WorkoutsPage en tab 1 | Acceso directo a exploración |
| `get_today_workout.dart` | 🔄 Calcula índice | Reemplaza hardcodeo |

---

## 🎓 CONCLUSIÓN

La arquitectura ahora proporciona:

✅ **Separación clara** entre cálculo automático (hoy) vs. selección manual (exploración)  
✅ **Reutilización** de RoutinePage en ambos flujos  
✅ **Escalabilidad** para agregar múltiples planes, filtros, estadísticas  
✅ **Mantenibilidad** con responsabilidades claras en cada capa  
✅ **Testabilidad** de lógica de negocio de forma aislada  

**El sistema está listo para producción y crecimiento futuro.**
