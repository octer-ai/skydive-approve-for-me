![Un robot con el emblema de Skydive rompe sus cadenas y vuela sobre las nubes](assets/skydive-free.png)

<h1 align="center">Skydive Approve for Me</h1>

<p align="center">
  <strong>Deja que Skydive vuele libre.</strong><br>
  Tómate un café mientras Skydive sigue trabajando.
</p>

<p align="center">
  <a href="../README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <strong>Español</strong>
</p>

## Qué hace en macOS

- **Hace clic en `Approve`.** Si dos comprobaciones seguidas detectan el mismo botón `Approve` como único candidato habilitado, hace clic una vez. Omite `Approve All` y los casos ambiguos.
- **Responde a las etiquetas flotantes.** Cuando aparece una etiqueta nueva en cualquier parte de la pantalla, espera cinco segundos desde el último cambio de texto. Luego escribe en Skydive un mensaje en chino que significa «Estoy de acuerdo. Sigue trabajando hasta terminar…» e intenta enviarlo una sola vez.

Puedes activar una función o ambas. El temporizador sigue activo aunque la etiqueta desaparezca. Si hay un borrador, la herramienta espera a que el campo esté vacío.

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
