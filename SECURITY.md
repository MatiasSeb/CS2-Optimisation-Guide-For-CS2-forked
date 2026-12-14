# Seguridad

El CS2 Tuning Kit corre como administrador y cambia configuracion de Windows, asi que un error de
seguridad aqui importa. Gracias por avisar.

## Que cuenta como problema de seguridad

- Algo que permita a un programa sin permisos de administrador conseguirlos a traves del kit
  (por ejemplo, editar un script que el kit ejecuta elevado).
- Un tweak que apague una proteccion que el perfil FACEIT Ready promete no tocar (HVCI, Secure
  Boot, TPM, SVM/IOMMU, Windows Update) o que deje Defender apagado sin avisar.
- Un ZIP de release que no coincida con su SHA256 publicado.

Un tweak que no da rendimiento o un error de la interfaz no es de seguridad: usa la plantilla de bug.

## Como reportarlo

No lo publiques en un issue. Usa **Security > Report a vulnerability** en este repositorio
(reporte privado de GitHub) e incluye:

- Version del kit y de Windows.
- Pasos para reproducirlo.
- Que puede hacer alguien que lo aproveche.

## Versiones con soporte

Solo la ultima release recibe correcciones. Si usas una version anterior, actualiza antes de reportar.
