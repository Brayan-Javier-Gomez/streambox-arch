ARCHITECTURE DECISION RECORDS (ADR) - STREAMBOX

Conjunto de decisiones de arquitectura (ADR) relacionadas con los Requerimientos No Funcionales (NFR) de la plataforma StreamBox.

------------------------------------------------------------

ADR-01: Cola de Mensajes (SQS/RabbitMQ) para el Pipeline Asíncrono de Transcodificación

Contexto:
- NFR-02 (Escalabilidad): se requiere procesar hasta 10,000 videos por hora en picos, con un throughput mínimo de 50 videos procesados por minuto y sin pérdida de mensajes de la cola.
- La transcodificación es un proceso pesado y asíncrono que no debe bloquear al usuario que sube el video.

Decisión:
Se adopta una cola de mensajes (Amazon SQS o RabbitMQ) como mecanismo de desacoplamiento entre la carga del video (S3 Landing) y el clúster de workers que ejecutan FFmpeg.

Consecuencias:
- Positivas: desacoplamiento del componente de carga y del de procesamiento, escalado independiente de workers, tolerancia a fallos del worker mediante reintentos y persistencia de mensajes, capacidad de absorber picos de carga.
- Negativas: se introduce latencia de encolamiento, complejidad operativa de la infraestructura de mensajería y necesidad de gestionar mensajes duplicados o fallidos (DLQ).

Estado: Aceptado.

------------------------------------------------------------

ADR-02: Estrategia de Almacenamiento en Caché Distribuida con CDN / Edge Servers

Contexto:
- NFR-01 (Rendimiento): se exige inicio de reproducción en máximo 2 segundos y conmutación de calidad en menos de 500 ms.
- NFR-03 (Disponibilidad): el servicio de distribución debe garantizar 99.9% de disponibilidad.
- El contenido multimedia debe servirse con mínima latencia a usuarios en distintas regiones.

Decisión:
Se distribuyen los fragmentos y manifiestos HLS/DASH a través de una red de servidores perimetrales (CDN/Edge) que actúa como caché distribuida, colocando contenido cerca del usuario final.

Consecuencias:
- Positivas: reducción drástica de latencia de reproducción, descarga de la carga del origen, alta disponibilidad por redundancia geográfica, capacidad de absorber picos de tráfico.
- Negativas: costos de la red CDN, actualización y sincronización de contenido entre los edge servers, y necesidad de estrategias de purga e invalidación de caché al modificar contenido.

Estado: Aceptado.

------------------------------------------------------------

ADR-03: Uso de FFmpeg y Formato de Salida HLS/DASH para la Transcodificación

Contexto:
- NFR-05 (Portabilidad de Formatos): se requiere generar salidas en 1080p, 720p y 4K, en HLS y DASH.
- NFR-04 (Seguridad): los fragmentos deben poder cifrarse y protegerse con firmas de URL.
- NFR-02 (Escalabilidad): los workers deben procesar videos de forma eficiente y paralela.

Decisión:
Se estandariza FFmpeg como motor de transcodificación en el clúster de workers, generando salidas en MPEG-TS segmentadas (HLS) y en formato DASH, con múltiples rendiciones (renditions) por resolución y bitrate.

Consecuencias:
- Positivas: FFmpeg es gratuito, maduro y compatible con múltiples códecs y contenedores; soporta el cifrado AES-128 de segmentos HLS; permite el escalado horizontal de workers.
- Negativas: alto consumo de CPU/GPU por instancia, necesidad de gestión de recursos y configuración fina de parámetros de codificación para mantener calidad/rendimiento.
- Nota: se omite deliberadamente la firma de URL como función de FFmpeg, la cual se delega a la capa de CDN.

Estado: Aceptado.

------------------------------------------------------------

ADR-04: Cifrado y Protección del Contenido (HTTPS/TLS, Cifrado en Reposo y Firma de URLs)

Contexto:
- NFR-04 (Seguridad): todo el contenido debe transmitirse cifrado en tránsito y en reposo, y los manifiestos/fragmentos deben protegerse mediante tokens de expiración (máx. 24 horas).
- NFR-01 (Rendimiento): la seguridad no debe degradar la latencia de reproducción.

Decisión:
Se aplica HTTPS/TLS en todos los canales de comunicación, cifrado en reposo en los buckets y almacenamiento persistente, y autenticación de URLs mediante tokens firmados con expiración (máx. 24 horas) gestionada por la capa de CDN y la API.

Consecuencias:
- Positivas: protección contra acceso no autorizado y hotlinking, cumplimiento de estándares de seguridad, control temporal de acceso.
- Negativas: complejidad en la generación y validación de tokens, gestión de claves, recurso de firma por cada solicitud y posible impacto mínimo en la latencia si no se cachea correctamente.

Estado: Aceptado.

------------------------------------------------------------

ADR-05: Arquitectura de Workers Escalables Horizontalmente con Tolerancia a Fallos

Contexto:
- NFR-02 (Escalabilidad): elasticidad para absorber picos de carga.
- NFR-03 (Disponibilidad): si un worker falla durante la codificación, la tarea debe reencolarse y completarse sin pérdida de datos.

Decisión:
El clúster de workers de transcodificación se diseña con escalado horizontal automático (autoscaling) basado en la profundidad de la cola de mensajes, y con un modelo de procesamiento en el que las tareas se marcan como finalizadas solo cuando el fragmento se almacena correctamente. Si el worker falla, el mensaje se reencola (o cae en una cola de mensajes no entregados, DLQ) para reprocesarse.

Consecuencias:
- Positivas: alta elasticidad y disponibilidad, recuperación automática ante fallos, cero pérdida de datos, procesamiento paralelo.
- Negativas: se requiere monitoreo continuo de la cola y de los workers, gestión de estados (idempotencia) para evitar procesamiento duplicado, y lógica de reintentos con backoff.

Estado: Aceptado.
