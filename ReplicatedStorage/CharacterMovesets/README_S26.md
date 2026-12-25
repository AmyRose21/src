# CharacterMovesets (mundo PursuitCore) — instalado en git S26

Contenido: 223 archivos del dump vivo del Studio del usuario (S25). Es la
copiA de `ReplicatedStorage.CharacterMovesets` del juego original PursuitCore
que el usuario pego a mano en Studio en la S19 y que hasta ahora SOLO existia
ahi (nunca en git). Esta carpeta la convierte en el arbol canonico.

## Estructura
- `InputControl/` — sistema de controles del juego original (291 lineas):
  abilities + barra + keybinds + carry/drop (G) + downed. Parches aplicados:
  - **S11**: `teammovesets` lee `char:GetAttribute("PursuitTeam") or char.Parent.Name`
    (el puente fijA PursuitTeam="Users" ANTES de clonar; ver
    pursuitCharacter.luau [7], "Bridges ANTES del InputControl").
  - **S26**: bloque de cooldown de salto (17 lineas, `StateChanged p9`)
    ELIMINADO — el salto de Dante queda 100% nativo del TD. Ver marcador
    dentro del script. Rollback: `s26_bloque_eliminado.txt` (repo download/).
  - `ServerRemote.meta.json` = RemoteEvent hijo (GUIA_SESION11 paso 6; el
    original se perdio con el dump; el validador real es DealDamage del
    pursuitHost, este remote solo recibe).
- `Users/` — movesets de supervivientes (Dante, Lilith, Mikaela, Tac9...).
  El InputControl carga `Users/<SelectedUser>` via LobbyGUI.
- `Zombies/` — movesets del lado terminator (Dante zombie, Mikaela zombie...).
- `Terminators/` — kits de los terminators del original.

## Ruta esperada en Studio
`game.ReplicatedStorage.CharacterMovesets` (la lee InputControl L6 y
statsProvider.provisionFromMovesets). Con Rojo: el GuardiaSoulHub.project.json
actual NO mapea ReplicatedStorage completo — si usas Rojo para sincronizar,
anade el mapping o sincroniza esta carpeta a mano como el resto del arbol.

## Que NO toca esta carpeta
Al ser contenido del juego original (movesets intactos, salvo InputControl),
los TD nativos no leen nada de aqui. Solo la lee el pipeline pursuit (bridge,
InputControl clonado al Backpack, statsProvider).
