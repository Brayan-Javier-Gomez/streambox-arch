REQUERIMIENTOS NO FUNCIONALES - STREAMBOX

Plataforma de procesamiento, transcodificación y distribución de video bajo demanda (VOD) y transmisiones en vivo a escala global.

NFR-01: Rendimiento (Latencia de Reproducción)

El sistema debe iniciar la reproducción de un video solicitado por el cliente en un máximo de 2 segundos después de la petición del manifiesto (.m3u8), y mantener una latencia de conmutación de calidad (bitrate switch) menor a 500 ms durante la reproducción adaptativa.

NFR-02: Escalabilidad (Elasticidad de la Cola de Transcodificación)

El clúster de workers de transcodificación debe escalar de forma automática para procesar un incremento de carga de hasta 10,000 videos en cola por hora (picos de carga), manteniendo un throughput mínimo de 50 videos procesados por minuto en nodos activos, sin pérdida de mensajes de la cola.

NFR-03: Disponibilidad (Tolerancia a Fallos)

El servicio de distribución debe garantizar una disponibilidad de 99.9% (tres nueves) mensual, lo que implica un tiempo máximo de inactividad de aproximadamente 43 minutos por mes. El pipeline de transcodificación debe ser tolerante a fallos: si un worker falla durante la codificación, la tarea debe reencolarse y completarse sin pérdida de datos.

NFR-04: Seguridad (Protección del Contenido)

Todo el contenido multimedia debe transmitirse cifrado (HTTPS/TLS en tránsito y cifrado en reposo en almacenamiento persistente). Los manifiestos y fragmentos HLS/DASH deben protegerse mediante firma y autenticación de URLs (tokens de expiración) para prevenir acceso no autorizado o hotlinking, con una expiración máxima de token de 24 horas.

NFR-05: Portabilidad de Formatos (Compatibilidad)

El sistema debe generar salidas en al menos 3 resoluciones (1080p, 720p, 4K) y 2 formatos de empaquetado (HLS y DASH), garantizando compatibilidad con navegadores modernos, dispositivos móviles iOS/Android y reproductores de TV inteligente, según las especificaciones estandarizadas del propio servicio.
