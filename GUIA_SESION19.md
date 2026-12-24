# Guía de instalación — Sesión 19: "las mecánicas de Dante funcionan con su equivalente TD"

## 1. Qué hace esta sesión (en una frase)

Los movesets REALES de Dante (Quick Swing + Wingbeat, los que copias de tu
PursuitCore) ahora cargan y funcionan en TD: sus `require(...)` encuentran
módulos ADAPTADOS al equivalente de tu juego (golpe→hitReg TD, stun→ApplyStun
TD, daño→la cadena oficial TD), **sin** que sus cuerpos grandes se vean
afectados por límites pensados para los R6 chicos.

**Regla de la sesión (acordada contigo):** PursuitCore es la versión
minimalista de este mismo linaje → nada se re-inventa, todo se ADAPTA al
equivalente; los personajes de PursuitCore son más grandes y NO deben verse
afectados por las restricciones/clamps R6.

## 2. Qué se instala (7 archivos de código + docs)

**NUEVOS (4) — módulos adaptados, NO copies los originales encima:**
| Archivo | Qué hace |
|---|---|
| `StarterGui/GameModules/AnimHandler.luau` | LoadAnimation igual al original; prefiere la Animation con el mismo nombre DENTRO del rig (Dante guarda sus anims así); nunca tira error. |
| `StarterGui/GameModules/HitboxModule.luau` | `createHitbox` con el volumen EXACTO que pide cada movimiento (4×5×6 Quick Swing, 7.5×7×7.5 Wingbeat — **sin clamps**); devuelve la parte golpeada → el moveset hace `Stun(v4.Parent…)`. Solo golpea al lado killer (exe/minion), nunca a otros supervivientes. |
| `StarterGui/GameModules/DamageModule.luau` | `Stun` → `stunning.ApplyStun` (EL stun oficial de TD); `Damage` → señal `pursuitDamageRequested` (hitReg aplica la MISMA cadena oficial: evasión→escudo→temporal→vida+heridas). Una sola vía de daño, nada paralelo. |
| `StarterGui/GameModules/StatusEffectIndicators.luau` | Mismas firmas; en TD (sin GameGUI) imprime solo en Studio; si copias el GameGUI real, lo respeta. |

**MODIFICADOS (3) — el puente, AMBAS ediciones siempre juntas:**
| Archivo | Qué cambió |
|---|---|
| `Server/game/misc/pursuitBridge.luau` (edición archivo único) | ① crea las `Variables` que cada moveset declara (`WingbeatJump`/`WingbeatReady`); ② crea `GameData.UserStacks` con entrada por personaje (los movesets la leen); ③ `Device="Mobile"` si juegas en touch; ④ **GameGUI si-falta** para el InputControl copiado (botones de habilidad + cooldowns funcionan); ⑤ **clamps R6 ELIMINADOS** del MakeHitbox (volúmenes tal cual) y tope fijo de 25 studs eliminado del DealDamage (el rango real = el volumen que pidió el movimiento). |
| `Server/game/misc/pursuitBridge/statsProvider.luau` (edición carpeta) | ① de arriba. |
| `Server/game/misc/pursuitBridge/pursuitHost.luau` (edición carpeta) | ②③④⑤ de arriba. |

## 3. Instalación (10 minutos)

1. Aplica el zip (lista en §5). Recuerda: si usas la edición carpeta del
   puente, aplica SUS archivos; si usas el ModuleScript único (Sesión 13,
   recomendado), aplica `pursuitBridge.luau` con todo el contenido.
2. **NO copies** los GameModules originales de PursuitCore encima de estos:
   los archivos de esta sesión son los adaptados a TD (los originales
   reinyectarían las dependencias rotas).
3. Copia de tu PursuitCore (igual que Sesión 11 §3.4): la carpeta
   `ReplicatedStorage.CharacterMovesets` (con `Users/Dante` y `InputControl`
   con su parche de 1 línea `PursuitTeam` + el `ServerRemote` RemoteEvent
   creado dentro). Los movesets de Dante van TAL CUAL, sin editar.
4. Si quieres la GUI de PursuitCore con sus botones bonitos: copia también tu
   `GameGUI` real — el puente detecta que existe y NO crea el si-falta (tu
   copia manda). Si no lo copias, funciona igual con el GameGUI mínimo
   provisionado (botones con icono/tecla/nombre y cooldowns contando).

## 4. Prueba de aceptación (en orden)

1. Play → selecciona Dante → `E` (Quick Swing): golpea al EXE
   (stun ~1-2 s, sonido de swing + fuego/hacha del rig, cooldown 22 s).
   Si estás solo vs EXE: `#Teams.Users <= 1` → stun doble (así es en el
   original, fiel).
2. `Q` (Wingbeat): apunta con la cámara y salta hacia ahí (invulnerable
   durante el vuelo); si le das al terminator → stun grande (1.5 s+) y el
   cooldown baja a 20 s.
3. Los botones de habilidad aparecen (icono + tecla + nombre) y su cooldown
   baja en vivo. En celular, el ClickPrompt del Wingbeat muestra su
   MobileFrame.
4. Golpea con Quick Swing a OTRO superviviente: NO le pasa nada (regla
   killer-side de TD: los movimientos de usuario solo dañan al EXE/minions).
5. Consola: líneas `[PursuitCore]` = diagnóstico vivo; cualquier error real
   aparece con su mensaje exacto ahí.

## 5. Contenido exacto del zip de la Sesión 19

```
StarterGui/GameModules/AnimHandler.luau            (NUEVO)
StarterGui/GameModules/HitboxModule.luau           (NUEVO)
StarterGui/GameModules/DamageModule.luau          (NUEVO)
StarterGui/GameModules/StatusEffectIndicators.luau (NUEVO)
Server/game/misc/pursuitBridge.luau                (modificado)
Server/game/misc/pursuitBridge/statsProvider.luau  (modificado, ed. carpeta)
Server/game/misc/pursuitBridge/pursuitHost.luau    (modificado, ed. carpeta)
docs/CACHE.md
docs/LEARNING.md
GUIA_SESION19.md
```

## 6. Rollback

- Los 4 GameModules: bórralos y Dante pierde las habilidades (el resto del
  puente no las necesita). El InputControl copiado morirá en su require →
  quítalo del Backpack/ReplicatedStorage si también reviertes movesets.
- El puente: revertí desde GitHub y volvé al zip de la Sesión 18 para
  movimiento/stun (nada de esta sesión toca esas correcciones — son aditivas).
