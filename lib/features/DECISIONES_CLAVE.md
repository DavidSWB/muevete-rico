// DECISIONES CLAVE DE ARQUITECTURA
// ═════════════════════════════════════════════════════════════════════════════
//
// Este documento explica las decisiones arquitectónicas clave tomadas en la
// refactorización del sistema de workouts y por qué se eligieron así.
//
// ═════════════════════════════════════════════════════════════════════════════
// 1. RoutinePage REQUIERE PARÁMETRO PlanDay
// ═════════════════════════════════════════════════════════════════════════════
//
// DECISIÓN: Hacer que PlanDay sea un parámetro REQUERIDO (required)
//
// ANTES:
//   class RoutinePage extends ConsumerStatefulWidget {
//     const RoutinePage({super.key});
//     // Dentro: ref.watch(todayWorkoutProvider)
//   }
//
// DESPUÉS:
//   class RoutinePage extends ConsumerStatefulWidget {
//     const RoutinePage({
//       super.key,
//       required this.workout,  ← PARÁMETRO REQUERIDO
//     });
//     final PlanDay workout;
//   }
//
// ✅ VENTAJAS:
//   1. Agnóstica al origen del PlanDay
//      - No asume que viene de todayWorkoutProvider
//      - Reutilizable desde cualquier flujo
//      - Testeable sin Riverpod
//
//   2. Separación clara de responsabilidades
//      - RoutinePage: Solo ejecuta entrenamiento
//      - HomePage/WorkoutsPage: Obtienen el PlanDay correcto
//      - Providers: Manejan la lógica de obtención
//
//   3. Facilita composición
//      - Puedes pasar el mismo RoutinePage en diferentes contextos
//      - Ejemplo: Simulación, preview, historial, etc.
//
//   4. Mejor para testing
//      - Puedes crear un PlanDay mock fácilmente
//      - No necesitas mockear Riverpod completo
//
// ❌ DESVENTAJAS:
//   1. Responsabilidad en el llamador
//      - HomePage/WorkoutsPage deben obtener el PlanDay correcto
//      - Riesgo de pasar null (se mitiga con required)
//
//   2. Código boilerplate
//      - Requiere líneas adicionales en HomePage/WorkoutsPage
//      - Pero es explícito y seguro
//
// 🎯 CONCLUSIÓN:
//    La claridad y la reutilización prevalecen sobre la brevedad.
//    Es mejor ser explícito que mágico.
//
// ═════════════════════════════════════════════════════════════════════════════
// 2. SEPARACIÓN CLARA DE FLUJOS
// ═════════════════════════════════════════════════════════════════════════════
//
// DECISIÓN: Crear dos rutas de navegación completamente separadas
//
// FLUJO 1: Entrenamiento de Hoy
//   HomePage → (Card "Entrenamiento de hoy") → RoutinePage(todayWorkout)
//
// FLUJO 2: Exploración
//   HomePage → (Card "Entrenamiento") → WorkoutsPage → RoutinePage(selectedDay)
//
// ✅ VENTAJAS:
//   1. Semántica clara
//      - Usuario entiende que "Entrenamiento de hoy" es automático
//      - Usuario entiende que "Entrenamiento" permite elegir
//
//   2. Experiencia de usuario mejorada
//      - "Hoy" muestra solo un botón (rápido)
//      - "Explorar" muestra una lista (flexible)
//
//   3. Lógica simplificada
//      - HomePage no necesita condicionales complejos
//      - WorkoutsPage se enfoca en una cosa: exploración
//
//   4. Escalabilidad
//      - Fácil agregar más flujos en el futuro
//      - Ejemplo: "Historial", "Recomendados", etc.
//
// ❌ DESVENTAJAS:
//   1. Navegación más explícita
//      - Más código en HomePage
//      - Pero es legible y mantenible
//
// 🎯 CONCLUSIÓN:
//    Separar flujos permite que cada uno evolucione independientemente.
//    Es el principio SRP (Single Responsibility Principle) aplicado.
//
// ═════════════════════════════════════════════════════════════════════════════
// 3. WorkoutsPage COMO FEATURE SEPARADA
// ═════════════════════════════════════════════════════════════════════════════
//
// DECISIÓN: Crear features/workouts/ como directorio separado
//
// ESTRUCTURA:
//   features/
//     ├── daily_training/  ← Cálculo del entrenamiento de hoy
//     └── workouts/        ← Exploración y selección manual
//
// ✅ VENTAJAS:
//   1. Separación clara de responsabilidades
//      - daily_training: Lógica de cálculo (business logic)
//      - workouts: UI para exploración (presentation)
//
//   2. Modularidad
//      - Puedes remover workouts sin afectar daily_training
//      - Cada feature es independiente
//
//   3. Facilita testing
//      - workouts tests no dependen de daily_training
//      - Cada feature tiene su contexto claro
//
//   4. Prepara escalabilidad
//      - Estructura lista para agregar:
//        features/active_pauses/
//        features/history/
//        features/recommendations/
//
// ❌ DESVENTAJAS:
//   1. Más directorios
//      - Estructura más profunda
//      - Pero organizada y clara
//
// 🎯 CONCLUSIÓN:
//    Es mejor tener una estructura modular desde el inicio.
//    Facilita el mantenimiento a largo plazo.
//
// ═════════════════════════════════════════════════════════════════════════════
// 4. plansProvider CARGA TODOS LOS PLANES
// ═════════════════════════════════════════════════════════════════════════════
//
// DECISIÓN: plansProvider = FutureProvider<List<Plan>>
//
// ALTERNATIVAS CONSIDERADAS:
//   A) Stream<List<Plan>> para actualizaciones en tiempo real
//   B) StateNotifier para caché local
//   C) FutureProvider simple (ELEGIDA)
//
// ✅ VENTAJAS DE LA OPCIÓN ELEGIDA (FutureProvider):
//   1. Simplicidad
//      - Una sola línea de code
//      - Fácil de entender y mantener
//
//   2. Suficiente para MVP
//      - La lista de planes raramente cambia
//      - Sincronización cada vez que se abre WorkoutsPage es aceptable
//
//   3. Menos overhead
//      - Sin watchers innecesarios
//      - Sin manejo de estado complejo
//
//   4. Fácil de iterar
//      - Si luego necesitas Stream, es cambio simple
//
// ❌ DESVENTAJAS:
//   1. Sin actualizaciones en tiempo real
//      - Si se agrega un plan, usuario no lo verá hasta reabrir
//      - Para MVP, es aceptable
//
//   2. Sin caché automático
//      - Cada apertura de WorkoutsPage hace query a Firestore
//      - Pero Firestore tiene caché local por defecto
//
// 🎯 DECISIÓN TÉCNICA (FUTURO):
//    Cuando necesites actualizaciones en tiempo real:
//
//    final plansProvider = StreamProvider<List<Plan>>((ref) async* {
//      final repo = ref.watch(planRepositoryProvider);
//      yield* repo.watchAllPlans();
//    });
//
// ═════════════════════════════════════════════════════════════════════════════
// 5. CÁLCULO DEL "ENTRENAMIENTO DE HOY"
// ═════════════════════════════════════════════════════════════════════════════
//
// FÓRMULA: currentIndex = completedWorkouts.length % daysPerWeek
//
// ✅ POR QUÉ ESTA FÓRMULA:
//   1. Simple y predecible
//      - Fácil de entender: módulo para rotación cíclica
//      - Ejemplo: 4 entrenamientos, 2 días → 4 % 2 = 0 (día 1)
//
//   2. Basada en conteo real
//      - Usa completedWorkouts como fuente única de verdad
//      - No depende de fecha (más robusto)
//
//   3. Automáticamente reinicia ciclo
//      - Después de 2 entrenamientos (plan 2d), vuelve al día 1
//      - No requiere reset manual
//
// ❌ CASOS EDGE:
//   1. Usuario comienza plan a mitad de semana
//      - La fórmula asume que comienza desde el día 1
//      - MITIGACIÓN: GetTodayWorkoutUseCase valida índice
//
//   2. Índice fuera de rango
//      - Si template.length < daysPerWeek
//      - MITIGACIÓN: Validación con if (currentIndex >= template.length)
//
// 🎯 ALTERNATIVAS RECHAZADAS:
//   A) Basado en fecha actual (DateTime.now())
//      ❌ Problema: No funciona si falta un día
//      ❌ Ejemplo: Plan 2d, pero usuario no entrena el jueves
//              → Quedaría desfasado
//
//   B) Almacenar "currentDay" en User
//      ❌ Problema: Requiere actualizar cada día
//      ❌ Overhead innecesario
//
//   C) Calcular basado en planStartDate
//      ❌ Problema: Si cambias planStartDate, rompe todo
//      ❌ Menos robusto
//
// 🎯 CONCLUSIÓN:
//    Basarse en completedWorkouts es la solución más robusta.
//    Refleja la realidad del usuario.
//
// ═════════════════════════════════════════════════════════════════════════════
// 6. NavigationContainer - AGREGAR WorkoutsPage COMO PESTAÑA
// ═════════════════════════════════════════════════════════════════════════════
//
// DECISIÓN: Agregar WorkoutsPage como segunda pestaña en bottom nav
//
// ANTES (4 pestañas):
//   [Inicio] [Progreso] [Perfil] [Pausas]
//
// DESPUÉS (5 pestañas):
//   [Inicio] [Workouts] [Progreso] [Perfil] [Pausas]
//
// ✅ VENTAJAS:
//   1. Acceso directo
//      - Usuario puede acceder a WorkoutsPage sin pasar por Home
//      - Más flexible
//
//   2. UI coherente
//      - Todas las funcionalidades en el mismo lugar
//      - Bottom nav es el navegador principal
//
//   3. Consistencia
//      - Otros features (Progreso, Perfil) también son pestañas
//      - Workouts merece el mismo trato
//
// ❌ DESVENTAJAS:
//   1. Bottom nav más cargado
//      - 5 items vs 4
//      - En algunos dispositivos se ve apretado
//
// 🎯 SOLUCIÓN FUTURA (si se carga):
//    // Opción 1: Remover "Pausas" (menos crítico)
//    [Inicio] [Workouts] [Progreso] [Perfil] [Pausas]
//
//    // Opción 2: Crear más niveles
//    [Inicio] [Explorar] [Progreso] [Perfil]
//    donde [Explorar] = Workouts + Pausas
//
//    // Opción 3: Mover Pausas a Perfil
//    [Inicio] [Workouts] [Progreso] [Perfil (con pausas)]
//
// 🎯 RECOMENDACIÓN:
//    Por ahora, 5 items es aceptable. Monitorea UX.
//    Si usuarios se quejan, implementa Opción 1 o 3.
//
// ═════════════════════════════════════════════════════════════════════════════
// 7. PROVIDERS RIVERPOD - DISEÑO
// ═════════════════════════════════════════════════════════════════════════════
//
// DECISIÓN: Todos los providers en training_providers.dart
//
// ✅ VENTAJAS:
//   1. Punto único de verdad
//      - Todos los providers del dominio en un lugar
//      - Fácil de encontrar y mantener
//
//   2. Fácil de inyectar
//      - Otros features importan de un solo lugar
//      - Evita imports circulares
//
//   3. Reutilizable
//      - workouts/, home/, daily_training/ comparten providers
//      - No duplican código
//
// ❌ DESVENTAJAS:
//   1. Acoplamiento
//      - Si training_providers crece, se vuelve monolítico
//      - MITIGACIÓN: Dividir en sub-features si crece mucho
//
// 🎯 ESTRUCTURA FUTURA (SI CRECE):
//    application/
//      ├── plan_providers.dart          (solo planes)
//      ├── exercise_providers.dart      (solo ejercicios)
//      ├── training_providers.dart      (solo entrenamientos)
//      └── combined_providers.dart      (reexporta todo)
//
//    // En otros features:
//    import '../application/combined_providers.dart';
//
// ═════════════════════════════════════════════════════════════════════════════
// RESUMEN DE DECISIONES
// ═════════════════════════════════════════════════════════════════════════════
//
// DECISIÓN                          RAZÓN                         TRADE-OFF
// ─────────────────────────────────────────────────────────────────────────────
// 1. PlanDay requerido              Agnóstico + reutilizable      Responsabilidad
//                                                                  en llamador
//
// 2. Dos flujos separados           Claridad semántica            Código más
//                                                                  explícito
//
// 3. workouts/ feature             Modularidad                   Más directorios
//
// 4. FutureProvider (no Stream)    Simplicidad para MVP          Sin RT updates
//
// 5. Fórmula con modulo            Robusto + eficiente           Edge cases
//                                                                  manejables
//
// 6. WorkoutsPage en bottom nav     Acceso directo               UI más cargada
//
// 7. Todos providers centralizados  Punto único de verdad        Puede crecer
//
// ═════════════════════════════════════════════════════════════════════════════
