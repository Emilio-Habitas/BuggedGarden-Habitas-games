# Bugged Garden

Un juego 2D hecho en [Godot Engine 4.7](https://godotengine.org/) donde debes defender tu flor dorada de una invasión de bichos, aplastándolos a tiempo antes de que la vida de la flor llegue a cero.

## Cómo jugar

- Elige tu **mano** (Asistencia, Normal o Fuerte) antes de empezar, cada una con distinto daño, velocidad de golpe y multiplicador de puntos.
- Elige la **dificultad** (Fácil, Normal, Difícil, Pesadilla) desde el menú principal — cambia la frecuencia de aparición de bichos, su daño, vida y la probabilidad de que aparezcan bichos "feroces" (más fuertes y que dan más puntos).
- Haz clic (o toca en móvil) sobre los bichos para golpearlos antes de que lleguen a la flor.
- Usa el botiquín (clic derecho en PC, botón dedicado en móvil) para curar a la flor con la vida acumulada por combos.
- Sobrevive el mayor tiempo posible y consigue el puntaje más alto — se guarda tu récord local.

## Requisitos para desarrollo

- [Godot Engine 4.7](https://godotengine.org/download) (versión Mono/.NET, ya que el proyecto usa C#/.NET además de GDScript)
- Para exportar a Android: Android SDK (platform-tools, build-tools, un keystore de debug) y un JDK 17+ completo, configurados en Editor Settings → Export → Android.
- Para exportar a iOS: macOS con Xcode instalado (no es posible generar el `.ipa` final desde Linux/Windows).

## Estructura del proyecto

- `garden.tscn` / `Flor.gd` — escena y lógica principal del juego (vida de la flor, game over, botiquín).
- `menu.tscn` / `menu.gd` — menú principal, selección de dificultad y panel de créditos.
- `seleccion_mano.tscn` / `seleccion_mano.gd` — selección de la mano de juego.
- `bicho.tscn`, `BichoBlanco.tscn`, `escarabajo.tscn`, `EscarabajoMutante.tscn` — los distintos tipos de bichos enemigos.
- `spawner_bichos.gd` — lógica de aparición de bichos según la dificultad seleccionada.
- `Global.gd` — autoload con configuración de dificultad, manos, sistema de puntos y combos.

## Compilar / exportar

Abre el proyecto en Godot Engine y usa **Proyecto → Exportar** para generar ejecutables de Windows, Linux, macOS, Android o iOS. Los presets ya están definidos en `export_presets.cfg`.

También puedes usar el workflow de GitHub Actions incluido en `.github/workflows/build.yml` para generar automáticamente ejecutables de Windows, Linux y macOS en cada tag de versión — ver la pestaña "Actions" del repositorio.

## Licencia

Este proyecto se distribuye bajo una licencia personalizada — ver [LICENSE.md](LICENSE.md). En resumen: puedes ver y modificar el código manteniendo la atribución al autor original, pero se requiere autorización explícita para uso comercial o para publicar/redistribuir el juego o versiones modificadas de él.

Para dudas o solicitudes de autorización: **warionv@gmail.com**
