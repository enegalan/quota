# Psicología aplicada a la web

Principio rector: persuadir mostrando el producto, no presionando. Quota es gratis de instalar y de código abierto según el README, así que no hay base legítima para urgencia ni escasez, y no se usan.

## Modelos que aplican y cómo

| Modelo | Aplicación en la web | Dónde |
| --- | --- | --- |
| Jobs to Be Done | Se contrata Quota para "llegar a la renovación sin quedarme sin cupo", no para "ver gráficas". El titular habla del resultado | Titular de portada |
| Contraste | Antes: panel que dice "has usado el 62 %". Después: "hoy puedes usar X". Mostrar los dos lados | Sección "problema" y "cómo funciona" |
| Activación y fricción (Fogg: motivación, habilidad, aviso) | Una sola acción principal: descargar. Instrucciones de instalación en tres pasos, con la solución al bloqueo de macOS ya incluida | Portada y `/download/` |
| Ley de Hick | Un solo botón principal por pantalla, navegación de cinco enlaces o menos | Cabecera |
| Efecto de gradiente de meta | Los tres pasos numerados de "cómo funciona" muestran el camino corto | Portada |
| Efecto IKEA | Calculadora interactiva donde el visitante mete su cupo y su fecha de renovación y ve su cupo diario | Isla de React |
| Pratfall (el pequeño defecto genera confianza) | Sección "Dónde Quota no encaja": solo macOS, no sandbox, bloqueo del primer arranque | `/download/` y `/privacy/` |
| Aversión al arrepentimiento | Eliminar el miedo antes de descargar: sin cuenta, sin pago confirmado como requisito, se desinstala arrastrando la app | Cerca del botón de descarga |
| Sesgo de statu quo | Mostrar que cambiar es barato: no hay migración, se conecta un proveedor y funciona | Pasos de instalación |
| Heurística de disponibilidad | Capturas reales de la barra de menús y del calendario hacen fácil imaginar el uso | Sección de producto |
| Mere exposure y reciprocidad | Contenido útil y gratuito (guías de pacing, calculadora) que no exige datos a cambio | Contenido futuro |
| Autoridad | Código abierto, historial de versiones y changelog público como señales de seriedad. Sin sellos inventados | Pie y `/changelog/` |

## Modelos que se descartan

- Escasez y urgencia: no hay cuenta atrás ni oferta real.
- Prueba social cuantitativa: no hay cifras verificadas. No se muestran contadores ni "miles de usuarios".
- Anclaje y decoy de precios: no hay planes (a confirmar).
- Zeigarnik y bucles abiertos artificiales: no hay formulario ni registro.
- Dark patterns de cualquier tipo: ventanas emergentes, casillas premarcadas, captura de email forzada.

## Orden de la portada (AIDA)

1. Atención: titular con la pregunta del producto y una captura de la barra de menús.
2. Interés: tres líneas sobre el problema (los paneles dicen lo gastado, no lo que puedes gastar).
3. Deseo: cómo funciona en tres pasos, seis funciones con su beneficio, ocho proveedores soportados.
4. Acción: botón de descarga repetido al final, con requisitos al lado (macOS 14 o posterior).

Confianza se coloca antes de la segunda aparición del botón: privacidad en cuatro viñetas (Llavero, sin cuenta, sin backend, datos locales).

## Principios de redacción

- Beneficio antes que función: "Sabes cuánto puedes usar hoy" antes que "cálculo de pacing".
- Números exactos y comprobables; nada de "hasta" o "más rápido".
- Frases cortas, voz activa, un tema por párrafo.
- Sin los tics de texto generado: contrastes "no es X, es Y", listas de tres por inercia, cierres grandilocuentes.
- Cada afirmación se puede rastrear a un fichero del repositorio.

## Hipótesis a probar tras el lanzamiento

Redactadas para poder refutarlas, con métrica y dirección:

1. Poner la captura de la barra de menús sobre el pliegue aumentará los clics en "Download" frente a un titular sin imagen. Métrica: clics en descarga por visita.
2. Incluir la solución del bloqueo de macOS junto al botón reducirá las issues de "no abre". Métrica: issues con ese tema por release.
3. La calculadora interactiva hará que más visitantes lleguen a la página de descarga. Métrica: porcentaje de sesiones con calculadora que pasan a `/download/`.

Sin analítica con cookies, la medición será con contadores sin identificación (ver 01-seo.md) y con conteo de descargas de GitHub Releases.
