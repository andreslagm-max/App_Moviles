# Guía para el informe PDF de evidencias

Archivo a entregar: `AI_Apellido_Nombre.pdf` (8 a 15 páginas).
Regla para **todas** las capturas: pie de figura explicando qué demuestra, y que se vea tu **usuario de GitHub** y la **fecha**.

| # | Sección | Qué capturar / escribir |
| ----- | ----- | ----- |
| 1 | Portada | Logo de Ecotec, asignatura, "Actividad Integradora", tu nombre, docente Gregorio Cruz, fecha. |
| 2 | Datos del equipo | Nombres, usuarios de GitHub, enlace a cada repo y tabla de rotación (A→B funcional, A→C calidad, etc.). |
| 3 | Descripción de la app | Objetivo, API JSONPlaceholder (`/todos`, `/users/{id}`), tema investigado: Provider. |
| 4 | Evidencia de funcionamiento | Inicio, Detalle, Favoritos, Nueva tarea (con errores de validación visibles), Cargando, Error + Reintentar (modo avión), persistencia (marcar favorito → cerrar app → reabrir). |
| 5 | Colaboración en tu repo | Settings → Collaborators (2 aceptados), los 2 PR recibidos con comentarios de revisión y merge, Insights → Contributors y Insights → Network. |
| 6 | Aportes en repos ajenos | 2 issues abiertos, 2 PR enviados (descripción, archivos cambiados, antes/después) y estado *Merged*. |
| 7 | Historial de commits | `git log --oneline --graph --all` o vista de commits de GitHub. |
| 8 | Investigación | Resumen de la sección 6 del README, fragmento `toggleFavorite` explicado, fuentes en APA. |
| 9 | Conflicto / protección de rama | Ver abajo. |
| 10 | Reflexión y conclusiones | Qué aportó la colaboración, qué mejorarías, autoevaluación con la rúbrica. |
| 11 | Enlaces | Repo, APK o video, PR enviados. |
| 12 | Declaración de IA **firmada** | Plantilla del enunciado, completada con la verdad (debe coincidir con el README). |

## Sección 9: regla de protección de `main` (pasos según la documentación de GitHub)

1. Repositorio → **Settings** → **Branches** (o **Rules → Rulesets**).
2. **Add branch protection rule** (o *New branch ruleset*), patrón `main`.
3. Activar **Require a pull request before merging** y **Require approvals: 1**.
4. Opcional: **Do not allow bypassing the above settings**.
5. Guardar y capturar la pantalla. Probar un `git push origin main` directo y capturar el rechazo.

Fuente: GitHub. (s.f.). *Managing a branch protection rule*. GitHub Docs. https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/managing-a-branch-protection-rule

## Checklist de la rúbrica

- [ ] `flutter analyze` → *No issues found!* (captura)
- [ ] `flutter test` → todas las pruebas pasan (captura)
- [ ] 15+ commits propios con Conventional Commits
- [ ] 3+ commits en cada PR enviado, ramas `feature/<usuario>-<mejora>` o `fix/<usuario>-<mejora>`
- [ ] Cada PR con descripción, capturas antes/después y `Closes #<n>`
- [ ] 2+ comentarios de revisión con sugerencias concretas en cada PR recibido
- [ ] APK en GitHub Releases o video de 2–3 min
- [ ] README con capturas reales y datos del autor completos
