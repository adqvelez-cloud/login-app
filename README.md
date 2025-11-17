📌 Requerimientos Funcionales (RF)

Proyecto: Planificador de estudios automatizado con Pomodoro

## 1. Gestión de Usuarios
RF-01. Registro de Usuario

El sistema debe permitir el registro de usuarios mediante correo electrónico y contraseña utilizando Firebase Authentication.

RF-02. Inicio de Sesión

El usuario podrá iniciar sesión con las credenciales previamente registradas.

RF-03. Cierre de Sesión

El sistema debe permitir cerrar sesión de forma segura.

RF-04. Recuperación de Contraseña

El usuario podrá recuperar o restablecer su contraseña mediante el correo registrado.

## 2. Gestión de Sesiones de Estudio (Pomodoro)
RF-05. Iniciar Temporizador Pomodoro

El usuario podrá iniciar un ciclo Pomodoro con tiempos configurados por defecto o personalizados.

RF-06. Pausar/Reanudar Temporizador

El sistema debe permitir pausar y reanudar el ciclo sin perder el conteo.

RF-07. Finalizar Ciclo

El sistema debe permitir finalizar manualmente un Pomodoro o descanso.

RF-08. Manejo Automático de Ciclos

Al terminar un ciclo de estudio, el sistema debe iniciar automáticamente un descanso (corto o largo según configuración).

RF-09. Notificaciones de Inicio y Fin

El sistema debe generar notificaciones push al inicio y finalización de cada sesión Pomodoro y descansos.

## 3. Personalización de la Técnica Pomodoro
RF-10. Configuración de Duración

El usuario podrá personalizar:

Duración del Pomodoro (estudio)

Duración del descanso corto

Duración del descanso largo

Número de ciclos antes de un descanso largo

## 4. Registro y Seguimiento de Productividad
RF-11. Registro de Sesiones de Estudio

El sistema debe registrar:

Fecha

Duración de estudio

Ciclos completados

Tiempo total de descansos

Pausas realizadas

RF-12. Cálculo de Tiempo Efectivo

El sistema debe calcular el tiempo efectivo de estudio por sesión.

RF-13. Histórico de Actividad

El usuario podrá visualizar un histórico de estudio diario, semanal y mensual.

## 5. Dashboard de Productividad
RF-14. Visualización de Métricas

El sistema debe mostrar estadísticas y gráficos relacionados con la productividad:

Tiempo total estudiado

Promedio diario

Ciclos completos

Comparativas semanales

RF-15. Actualización en Tiempo Real

Las métricas del dashboard deben actualizarse automáticamente conforme el usuario complete ciclos y sesiones.

## 6. Gestión Manual de Tareas/Sesiones
RF-16. Creación Manual de Tareas o Sesiones

El usuario podrá registrar tareas o sesiones de estudio manualmente.

RF-17. Asociación de Tareas con Pomodoro

El usuario podrá asociar un Pomodoro a una tarea específica si lo desea.

## 7. Interfaz y Navegación
RF-18. Navegación entre Pantallas

La aplicación debe permitir navegar entre:

Login

Temporizador

Dashboard

Historial

Ajustes

RF-19. Estado Persistente

El temporizador Pomodoro debe continuar funcionando aunque el usuario cambie de pantalla.

## 8. Almacenamiento de Datos
RF-20. Sincronización con Firebase

El sistema debe almacenar en Firebase:

Sesiones de estudio

Estadísticas

Configuración personalizada del usuario

RF-21. Modo Offline (Opcional)

El sistema podrá almacenar datos localmente cuando no haya conexión a internet y sincronizarlos más tarde.