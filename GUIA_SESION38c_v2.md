# GUIA SESION 38c v2 — el fix REAL del salto (FIRMA C) + tu hallazgo del HipHeight

## 1. De donde salio tu "2.2" (y por que NO es el bug del salto)

Tu medicion es correcta y tiene explicacion limpia:

- La tabla de stats (morphs) define a dante con HipHeight 1.75 (diseno
  S12: el rig anidado va a tamano nativo).
- En mapas OM el juego multiplica el HipHeight de tabla ×1.25:
  1.75 × 1.25 = **2.1875 ≈ 2.2** — exactamente lo que mediste.
- El rig de Dante es tamano nativo (nunca pasa por el ScaleTo: el ruteo
  lo excluye) y su propio humanoid tiene HipHeight 2.2 → el proxy
  flotando a 2.1875 deja los pies del rig justos en el piso. Si lo
  bajaras a 1.75, Dante quedaria hundido medio stud en el suelo.
- El resto de personajes usa valores menores porque SUS cuerpos dummy
  (que si se escalan ×1.25 en mapas OM) son mas bajos. "Max 1.75 para el
  resto" es exactamente lo esperado.

Conclusion: el 2.2 quedate tranquilo — es el unico valor que alinea a
Dante con el piso. No bloquea el salto (el estado Jumping no depende del
HipHeight).

## 2. Lo que faltaba: default.luau (el fix REAL del salto)

Tu commit 280c5b5 aplico la S38c v1 (morphs + danteAnimator) + tu
DanteJumpDiag + el fix de abilityBasics (buen catch). Pero la v1 del zip
NO traia default.luau porque el diagnostico del FIRMA C llego despues.
**Mientras no se aplique, el salto sigue muerto** — la causa es el
cooldown de salto del CLIENTE (default.luau): al aterrizar deshabilita el
estado Jumping 1.8s y lo re-habilita solo si stats.canJump == true...
atributo que NADIE escribe en el flujo normal. Resultado: tras tu primer
salto+aterrizaje, Jumping queda muerto para siempre — caminando normal,
sin stun (tenias razon).

Este zip trae:
- **StarterGui/client/default.luau** — los 3 gates de re-habilitacion
  pasan a "canJump ~= false" (vacio = sin restriccion; solo un false
  explicito de un agarre bloquea, como debe ser) + backup si un knockback
  se quita sin avisar + prints [FIRMA-C S38c].
- **Client/DanteJumpDiag.client.luau (v2)** — tu diag, ahora con los dos
  valores que DECIDEN: JumpEnabled (GetStateEnabled(Jumping)) y el
  canJump de PlayerGui.stats (el gate real; el canJump del character es
  otra instancia y confundia). La firma en vivo del bug: llega
  ">>> JumpRequest recibido", nunca aparece "StateChanged -> Jumping", y
  JumpEnabled=false.

## 3. Prueba de aceptacion en Studio

1. Aplica el zip (default.luau reemplaza, DanteJumpDiag reemplaza).
2. Elige a Dante y salta 3+ veces (espera ~2s entre saltos):
   - Cada salto debe despegar (no solo el primero).
   - Consola: "[FIRMA-C S38c] salto re-habilitado tras cooldown
     (canJump=...)" por cada ciclo, y en el diag "StateChanged ->
     Jumping" al picar espacio.
3. Si un salto se bloquea: la consola dira "[FIRMA-C S38c] salto sigue
   bloqueado: canJump=false (grab/knockback activo)" — avisa si aparece
   sin que te este agarrando nadie.
4. Tranquilo con el HipHeight: dejalo en 2.2 (no tocar).

## 4. Estado del repo vs este zip

- Ya aplicado por ti (280c5b5): morphs (Animate ON + hook S21 + guardian),
  danteAnimator (deferente), fix abilityBasics, docs v1.
- Nuevo en este zip: default.luau, DanteJumpDiag v2, docs v2.
- Cuando el salto este confirmado, borra DanteJumpDiag (es temporal).
