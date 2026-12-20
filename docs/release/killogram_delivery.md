# Killogram — Entrega para tiendas y web

Fecha: 2026-12-18.

## Archivos finales

Las copias operativas están en `~/Downloads/Killogram-2026-12-18/` en
CachyOS y `/Users/macmini/Downloads/Killogram-2026-12-18/` en la Mac mini.
Los archivos generados se guardan fuera del repositorio. El inventario
`SHA256SUMS` acompaña ambas copias.

| Archivo | Uso |
| --- | --- |
| `Killogram-App-Store-UK-iPhone-6.3.zip` | Seis PNG sueltos numerados, 1206 × 2622, inglés UK, sRGB sin transparencia. Se quitó el contador de la esquina superior derecha de todas las piezas. |
| `preview-iphone-6.3.jpg` | Vista de las seis piezas aprobadas, en orden. |
| `chrome-to-iphone-6.3.png` | Lámina adicional en inglés UK sobre el editor Chrome y la rutina en iPhone. Está fuera del ZIP de seis capturas. |
| `Killogram-Guide-EN.pdf` / `Killogram-Guide-ES.pdf` | Guías ilustradas A4 de 13 páginas, en inglés británico y español. |
| `Killogram-Guide-EN-PNG.zip` / `Killogram-Guide-ES-PNG.zip` | Una imagen numerada de 1488 × 2105 por página, para subir a la web. |
| `Killogram-Chrome-0.2.6.zip` | ZIP de carga para Chrome Web Store, con el manifiesto en la raíz y acceso directo por correo/OTP. |

Las capturas móviles de la ficha vienen de Killogram ejecutándose en un
simulador iOS con datos de ejemplo. Las guías combinan esas capturas, vistas
Flutter adicionales y la extensión real ejecutada en Chromium con datos
de prueba. La lámina adicional muestra un ejemplo de la rutina, no una
prueba del traspaso real.

## Landing

El código y sus recursos web optimizados están en [`website/`](../../website/).
La landing usa las capturas aprobadas y funciona como sitio estático
en inglés UK. Para previsualizar o publicar, servir `website/` como raíz;
ver el [comando local](../../README.md#landing-de-killogram).

## Punto de publicación

- **App Store Connect:** usar la localización inglesa UK y subir las seis
  imágenes en su orden. La publicación y la distribución iOS siguen
  pendientes.
- **Chrome Web Store:** [generar o probar el ZIP](../setup/chrome_routine_builder.md),
  completar ficha y privacidad, probar Chrome → iPhone con la misma cuenta
  y enviar a revisión cuando corresponda.
