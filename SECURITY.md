# Seguridad / Security

[Espanol](#espanol) | [English](#english)

## Espanol

El CS2 Tuning Kit corre como administrador y cambia configuracion de Windows, asi que un error de
seguridad aqui importa. Gracias por avisar.

### Que cuenta como problema de seguridad

- Algo que permita a un programa sin permisos de administrador conseguirlos a traves del kit
  (por ejemplo, editar un script que el kit ejecuta elevado).
- Un tweak que apague una proteccion que el perfil FACEIT Ready promete no tocar (HVCI, Secure
  Boot, TPM, SVM/IOMMU, Windows Update) o que deje Defender apagado sin avisar.
- Un ZIP de release que no coincida con su SHA256 publicado.

Un tweak que no da rendimiento o un error de la interfaz no es de seguridad: usa la plantilla de bug.

### Como reportarlo

No lo publiques en un issue. Usa **Security > Report a vulnerability** en este repositorio
(reporte privado de GitHub) e incluye:

- Version del kit y de Windows.
- Pasos para reproducirlo.
- Que puede hacer alguien que lo aproveche.

### Versiones con soporte

Solo la ultima release recibe correcciones. Si usas una version anterior, actualiza antes de reportar.

## English

The CS2 Tuning Kit runs as administrator and changes Windows settings, so a security bug here
matters. Thanks for reporting it.

### What counts as a security problem

- Anything that lets a program without administrator rights gain them through the kit (for
  example, by editing a script the kit runs elevated).
- A tweak that turns off a protection the FACEIT Ready profile promises not to touch (HVCI, Secure
  Boot, TPM, SVM/IOMMU, Windows Update) or that leaves Defender off without warning.
- A release ZIP that does not match its published SHA256.

A tweak that gives no performance or an interface bug is not a security issue: use the bug
template.

### How to report it

Do not post it in an issue. Use **Security > Report a vulnerability** in this repository (GitHub
private reporting) and include:

- Kit and Windows version.
- Steps to reproduce it.
- What someone exploiting it could do.

Reports in English or Spanish are both fine.

### Supported versions

Only the latest release gets fixes. If you use an older version, update before reporting.
