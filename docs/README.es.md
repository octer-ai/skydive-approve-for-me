# Skydive Approve for Me

[English](../README.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · **Español**

Automatiza dos acciones de Skydive en macOS. Puedes activar una o ambas.

1. **Hacer clic automáticamente en `Approve`.** Si dos comprobaciones consecutivas detectan un único botón `Approve` habilitado en Skydive y es el mismo, la herramienta hace clic una vez. Omite `Approve All` y los casos ambiguos.
2. **Escribir y enviar un mensaje de consentimiento cuando aparece una etiqueta flotante nueva.** Cuando Skydive muestra una etiqueta en cualquier parte de la pantalla, la herramienta espera cinco segundos desde el último cambio de texto. Luego escribe en Skydive un mensaje en chino que, en resumen, dice «Estoy de acuerdo. Sigue trabajando hasta terminar» e intenta enviarlo una sola vez. El temporizador sigue activo aunque desaparezca la etiqueta. Si hay un borrador, espera a que el campo esté vacío.

> [!WARNING]
> Las herramientas no evalúan la solicitud. La [respuesta predeterminada en chino](usage.md#what-triggers-an-action) da un consentimiento general para continuar. El reconocimiento de texto puede fallar. Úsalas solo cuando sea seguro aprobar sin supervisión.

## Instalar con Codex

Copia estas instrucciones en Codex en tu Mac.

```text
Instala https://github.com/octer-ai/skydive-approve-for-me en este Mac.
Clona el proyecto en ~/Projects/skydive-approve-for-me o reutiliza una copia del
mismo repositorio. Conserva los cambios locales. Comprueba que estén instalados
Skydive y las herramientas de línea de comandos de Xcode. Activa la aprobación
automática y la respuesta de consentimiento predeterminada. Ejecuta make start
y luego make status. Si macOS requiere permisos, dime qué aplicación y ajuste
debo autorizar y continúa cuando lo haga. Comprueba ambos procesos sin provocar
aprobaciones reales ni enviar mensajes de prueba. Explícame cómo detenerlos.
```

## Instalación manual

Abre Terminal en un Mac con Skydive y las herramientas de línea de comandos de Xcode. Si te faltan estas últimas, ejecuta primero `xcode-select --install`.

```sh
git clone https://github.com/octer-ai/skydive-approve-for-me.git
cd skydive-approve-for-me
make start
```

En **Ajustes del Sistema → Privacidad y seguridad**, permite que Terminal use **Accesibilidad** y, para reconocer anotaciones, **Grabación de pantalla**. Si macOS te lo pide, vuelve a abrir Terminal y ejecuta `make start` en la carpeta del proyecto.

| Acción | Comando |
| --- | --- |
| Iniciar una herramienta | `make start-approve` o `make start-reply` |
| Ver el estado | `make status` |
| Detener una o ambas | `make stop-approve`, `make stop-reply` o `make stop` |

Mantén abiertas las ventanas de Terminal. Las herramientas no se inician al entrar en tu cuenta. Para una comprobación de solo lectura, ejecuta `make && ./ApproveProbe Skydive`.

[Funcionamiento y privacidad](usage.md) · [Cómo contribuir](../CONTRIBUTING.md) · [Licencia MIT](../LICENSE)
