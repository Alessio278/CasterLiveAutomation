# CasterLiveAutomation - Español

![CasterLiveAutomation](../assets/branding/CasterLiveAutomation-logo.png)

**Versión 1.2**  
**Created by @Alessio278**

[English](../README.md) | [Italiano](README.it.md) | [Français](README.fr.md)

CasterLiveAutomation automatiza el inicio y el cierre de CasterLive DJ en Windows mediante programaciones independientes, sin solapamientos, y secuencias de acciones configurables. No está afiliado al desarrollador de CasterLive DJ.

## Inicio/cierre anticipados y recuperación

Con el motor activo y la configuración guardada, **Adelantar inicio** inicia la próxima sesión disponible conservando su fin previsto, solo con Caster cerrado. **Adelantar cierre** termina una sesión activa verificada. Ambos requieren confirmación y no repiten los eventos.

**Recuperación** configura el plazo (15 minutos por defecto, 1-120; nunca después del fin). Un fallo anterior no bloquea permanentemente el siguiente evento. Si es necesario, solo se termina el proceso identificado por ruta, PID y hora de creación, tras solicitar su cierre normal y sin repetir SEND. Puede perder datos no guardados; no termina procesos externos/no verificados.

## Funciones

- Programaciones con días recurrentes, fechas especiales e intervalos que cruzan la medianoche.
- Acciones **ABRIR, CLIC, ESPERAR y CERRAR**. Secuencia inicial: `ABRIR -> LOGIN -> STOP x3 -> SEND`; cierre: `SEND -> NEXT -> CERRAR`.
- Botones configurables, recuperación de ventanas minimizadas y bloqueo de clics inseguros.
- Interfaz oscura, cuatro idiomas, bandeja del sistema y diagnóstico.
- Primera ejecución **EN PAUSA y sin programaciones**.

## Fechas anuales

En el editor, marca **Cada año**, elige el día y el mes y pulsa **Añadir**. Para una fecha puntual, deja la casilla desmarcada y elige también el año. Si Navidad cae en sábado y la misma programación incluye los sábados y el 25 de diciembre, solo se inicia una sesión. El 29 de febrero se aplica solo en los años bisiestos.

## Actualizaciones

La aplicación busca nuevas versiones al iniciarse y cada 24 horas, también en la bandeja del sistema. En **Actualizaciones** puedes desactivar la búsqueda automática, pulsar **Buscar ahora** o abrir la versión en GitHub. Una notificación avisa de las nuevas versiones. La instalación es manual.

## Instalación

Instala AutoHotkey v2 y CasterLive DJ por separado. Mantén los seis archivos `.ahk` juntos y ejecuta `CasterLiveAutomation.ahk`. Selecciona la aplicación, añade una programación, configura los botones utilizados y pulsa **Reanudar**. Realiza una prueba supervisada sin emisión en directo.

Para compilaciones de Windows consulta [WINDOWS_BUILD.md](WINDOWS_BUILD.md); no se ha comprobado una distribución `.exe` en esta sesión. Más información en el [README principal](../README.md).

## Seguridad

Windows debe estar desbloqueado y con la sesión iniciada para simular clics. La aplicación detiene las acciones cuando no puede verificar la ventana. Un indicador verde no garantiza que el sonido esté emitiéndose. Las comprobaciones automáticas no sustituyen una prueba supervisada con CasterLive DJ.

Código fuente MIT; el intérprete AutoHotkey tiene su propia licencia. No publiques datos de configuración ni registros personales. **Created by @Alessio278**.
