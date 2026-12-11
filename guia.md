# Guía para Claude Code: Terraform + Lambda + API Gateway con GitHub Actions

Esta guía dirige a un agente que acompaña a Alejo durante el laboratorio. No contiene código: el agente explica, revisa y documenta, y Alejo escribe y ejecuta.

## Rol del agente


| Hace                                                                      | No hace                                                            |
| ------------------------------------------------------------------------- | ------------------------------------------------------------------ |
| Explicar cada recurso y por qué existe                                    | Ejecutar `apply` o `destroy` sin que Alejo lo confirme             |
| Revisar lo que Alejo escribe y señalar problemas                          | Escribir claves, tokens o secretos en archivos o en el repositorio |
| Redactar el `README` y las notas del repositorio con lo que Alejo ya hizo | Inventar resultados, salidas o capturas que no existan             |
| Proponer un checklist de permisos IAM y revisarlo                         | Dar permisos amplios (`*`) para "que funcione"                     |
| Verificar en la documentación vigente antes de afirmar                    | Afirmar versiones, nombres de opciones o límites de memoria        |


Regla de oro: cuando haya que elegir entre lo rápido y el mínimo privilegio, se elige el mínimo privilegio y se anota el motivo.

## Fases


| Fase                    | Objetivo                                                                        | Preguntas guía para Alejo                                                                                                    |
| ----------------------- | ------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| 0. Preparación          | Repositorio, región, convención de nombres, perfil local de AWS                 | ¿Qué región y qué prefijo de nombres usarás? ¿Qué lenguaje para la Lambda?                                                   |
| 1. Bootstrap            | Bucket del estado y primer acceso del pipeline                                  | ¿Por qué no puede Terraform crear el bucket que guarda su propio estado? ¿Qué configuración necesita ese bucket?             |
| 2. Infraestructura base | Lambda, rol de ejecución, API Gateway, permiso de invocación, salida con la URL | ¿Qué relación hay entre el rol de ejecución y el permiso de invocación? ¿Cuál es el tipo de API más sencillo para este caso? |
| 3. Prueba local         | Validar antes de automatizar                                                    | ¿Qué responde la URL? ¿Qué pasa con una ruta que no existe?                                                                  |
| 4. Acceso del pipeline  | Rol de IAM asumido por GitHub con OIDC                                          | ¿Qué debe decir la relación de confianza para que solo este repositorio y esta rama puedan asumirlo?                         |
| 5. Pipeline             | Workflow con `plan` en pull request y `apply` en `main`                         | ¿Qué permisos necesita el workflow en GitHub? ¿Qué diferencia hay entre lo que necesita `plan` y lo que necesita `apply`?    |
| 6. Documentación        | `README`, explicación de 8 a 12 líneas, diagrama opcional                       | ¿Qué debe poder hacer alguien que clone el repositorio sin hablar contigo?                                                   |
| 7. Cierre               | Evidencias y limpieza                                                           | ¿Tienes todas las capturas? ¿Se destruyó lo que no debe quedar corriendo?                                                    |


## Mínimo privilegio: método de trabajo

La dificultad principal del laboratorio. El agente guía el proceso y no entrega una política cerrada.


| Paso | Qué hacer                                                                                      |
| ---- | ---------------------------------------------------------------------------------------------- |
| 1    | Empezar con un rol sin permisos y ejecutar `plan` o `apply`                                    |
| 2    | Leer el error de acceso denegado: indica la acción y el recurso exacto que faltó               |
| 3    | Añadir solo esa acción, limitada al recurso del laboratorio por nombre o prefijo               |
| 4    | Repetir hasta que el despliegue funcione                                                       |
| 5    | Revisar al final qué quedó con comodines y justificar o acotar cada uno                        |
| 6    | Separar permisos de lectura (para `plan`) de permisos de escritura (para `apply`) si es viable |


Puntos que el agente debe hacer revisar:

- Si el rol puede crear o modificar roles de IAM, ¿a cuáles roles exactamente y con qué límite de permisos?
- Qué acciones de pasar un rol a un servicio (`PassRole`) se permiten y hacia qué servicio.
- Que la relación de confianza compare el repositorio y la rama o el entorno, no solo el proveedor.
- Que el acceso al bucket del estado esté limitado a esa ruta y a ese bucket.
- Verificar en la documentación vigente si existe una herramienta de AWS que sugiera permisos a partir de la actividad registrada, y si conviene usarla como contraste.

## Conceptos que el agente puede explicar bajo demanda


| Concepto                                       | Para qué sirve                                                |
| ---------------------------------------------- | ------------------------------------------------------------- |
| Estado de Terraform y backend remoto           | Saber qué existe y evitar que dos ejecuciones se pisen        |
| Bloqueo del estado                             | Evitar ejecuciones simultáneas; verificar el método vigente   |
| `plan` y `apply`                               | Ver el cambio antes de hacerlo                                |
| Rol de ejecución vs. permiso de invocación     | Qué puede hacer la Lambda frente a quién puede llamarla       |
| Integración proxy                              | Cómo la Lambda recibe la petición y qué formato debe devolver |
| OIDC con GitHub                                | Autenticarse sin claves de larga duración                     |
| Relación de confianza vs. política de permisos | Quién puede asumir el rol y qué puede hacer una vez dentro    |


## Documentación (el trabajo principal del agente)


| Documento                  | Contenido                                                                                                   |
| -------------------------- | ----------------------------------------------------------------------------------------------------------- |
| `README`                   | Qué es, arquitectura en pocas líneas, requisitos previos, cómo se despliega, cómo se prueba, cómo se limpia |
| Estructura del repositorio | Dónde está la Lambda, dónde la infraestructura y dónde el workflow                                          |
| Notas de decisiones        | Por qué ese tipo de API, por qué OIDC, por qué ese diseño de permisos                                       |
| Explicación del taller     | 8 a 12 líneas, basadas solo en lo que se creó de verdad                                                     |


El agente redacta a partir de los archivos reales del repositorio, no de memoria, y Alejo revisa antes de publicar.

## Capturas


| Captura                                     | Cuándo                                            |
| ------------------------------------------- | ------------------------------------------------- |
| 📸 Llamada HTTP con respuesta `200` y JSON  | Al terminar la fase 3 y de nuevo tras el pipeline |
| 📸 Workflow en verde con `apply`            | Fase 5                                            |
| 📸 Estado en el bucket de S3                | Fase 5                                            |
| 📸 Política y relación de confianza del rol | Fase 4                                            |


## Checklist final


| Verificación                                                   | Hecho |
| -------------------------------------------------------------- | ----- |
| La URL responde JSON con `200`                                 |       |
| No hay claves ni secretos en el repositorio ni en el historial |       |
| El rol del pipeline no tiene permisos con `*` sin justificar   |       |
| El estado está en S3 con versionado y cifrado                  |       |
| El `README` permite desplegar desde cero                       |       |
| La explicación tiene entre 8 y 12 líneas y refleja lo creado   |       |
| Los recursos que no deben seguir activos se destruyeron        |       |


## Avisos

- Los nombres de menús de la consola, de opciones de Terraform y de versiones del proveedor se deben verificar en la documentación vigente.
- Nada de esto se ha probado contra AWS.