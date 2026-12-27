# GUIA SESION 38c v3 — salto en pendientes: HipHeight + anti-cuna

## 1. QUE PASO (resumen de la investigacion)

Tu observacion del HipHeight 2.2 era LA pista correcta — y era una
regresion mia, no diseno:

- El sistema viejo dejaba el proxy de Dante a **1.75 directo** en todos
  los mapas (como el resto de personajes: "el max es 1.75").
- Una entrada que puse en la tabla de stats del TD lo metio a la regla de
  mapas OM que multiplica **×1.25** → 1.75 × 1.25 = **2.1875 ≈ tu 2.2**.
- Resultado: el rig flotaba medio stud del piso y el salto moria sobre
  todo en pendientes. Tu memoria lo confirma: cuando el cuerpo estaba
  invisible (sin el rig soldado) el salto andaba normal — el proxy solo
  tiene fisica limpia; el rig soldado flotando era el problema.
- Agujero extra: los agarres del EXE dejan colisiones ON en partes del
  personaje al soltar, y el TD le pone friccion 2.0 a toda parte "leg" —
  si las piernas del rig tocan el piso, el salto se pega al suelo.

## 2. ESTE ZIP (aplica TODO — sobre todo default.luau, que falta 2 veces)

- **StarterGui/client/default.luau** — EL FIX DEL SALTO (FIRMA C): la
  re-habilitacion tras el cooldown exigia stats.canJump == true, atributo
  que nadie escribe → tras el primer salto+aterrizaje el estado Jumping
  quedaba muerto para siempre. Ahora: "canJump ~= false" (vacio = sin
  restriccion) + backup de knockback + prints [FIRMA-C S38c].
  **OJO: en los commits 280c5b5 y 48c112b este archivo NO entro —
  aplica el de este zip o el salto sigue igual.**
- **Server/game/morphs.server.luau** (v3) — Dante fuera de la tabla del
  TD (nunca mas ×1.25), HipHeight pineado a 1.75 fiel al viejo, revert
  instantaneo de CanCollide en las partes del rig y guardian que
  re-asegura. (El resto del archivo es igual al que ya tienes aplicado.)
- **Client/DanteJumpDiag.client.luau** (v3) — tu diag + los valores
  decisivos (JumpEnabled, stats.canJump) + telemetria fisica del rig:
  suelas sobre el piso y partes colisionando.
- docs/CACHE.md (35.6 y 35.7) + docs/LEARNING.md.

## 3. PRUEBA DE ACEPTACION (en pendiente, que es donde falla)

1. Aplica los 3 archivos del zip (default.luau incluido).
2. Elige a Dante y verifica en consola la telemetria:
   `[JUMPDIAG] rig: ... suelas sobre el piso: ~0.00 ... partes
   colisionando: 0` — con el fix, siempre.
3. Salta 3+ veces en PISO PLANO (espera ~2s entre saltos): todos deben
   despegar + aparece `[FIRMA-C S38c] salto re-habilitado tras cooldown`.
4. Salta 3+ veces en PENDIENTE (el lugar donde fallaba): todos deben
   despegar igual.
5. Si algo falla, copiame las DOS lineas del diag del momento exacto:
   la de `[JUMPDIAG] char=...` (State, JumpEnabled, Floor) y la de
   `[JUMPDIAG] rig: ...` — con eso el siguiente diagnostico es directo.

## 4. Estado del repo vs este zip

- Ya aplicado por ti: morphs S38c v1 + danteAnimator + fix abilityBasics
  (280c5b5) + DanteJumpDiag v2 + guia v2 (48c112b).
- Nuevo aqui: morphs v3 (reemplaza), default.luau (FALTA, aplicar!),
  DanteJumpDiag v3 (reemplaza).
- Cuando el salto este confirmado, borra DanteJumpDiag (es temporal).
