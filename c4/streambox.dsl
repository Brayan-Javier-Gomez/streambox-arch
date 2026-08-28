workspace "StreamBox" "Plataforma de Streaming de Video (VOD y en vivo) con procesamiento, transcodificación y distribución a escala global." {

    !identifiers hierarchical

    model {

        u = person "Creador" "Usuario que sube videos en alta resolución (4K)."
        v = person "Espectador" "Usuario final que reproduce el contenido de forma adaptativa."

        s = softwareSystem "StreamBox" "Sistema de procesamiento, transcodificación y distribución de video bajo demanda (VOD) y transmisiones en vivo." {

            landing = container "S3 Landing" "Bucket de almacenamiento donde el creador sube el archivo de video original. Almacenamiento de objetos." {
                tags "Storage"
            }

            queue = container "Cola de Mensajes" "Cola de eventos (SQS/RabbitMQ) que dispara el pipeline asíncrono de transcodificación." {
                tags "MessageQueue"
            }

            workers = container "Workers de Transcodificación" "Clúster de nodos de trabajo que ejecutan FFmpeg para dividir el video en fragmentos y codificarlo en múltiples resoluciones (1080p, 720p, 4K) y formatos (HLS/DASH)." {
                tags "Worker"
            }

            storage = container "Almacenamiento Persistente" "Repositorio de fragmentos codificados listos para distribución." {
                tags "Storage"
            }

            cdn = container "CDN / Edge Servers" "Red de servidores perimetrales que distribuye los fragmentos y manifiestos con mínima latencia. Caché distribuida." {
                tags "CDN"
            }

            api = container "API / Backend" "Capa de orquestación que recibe las peticiones del cliente, gestiona la reproducción adaptativa y expone el manifiesto .m3u8." {
                tags "Backend"
            }

            business = softwareSystem "Sistema de Negocio" "Sistema externo de gestión de usuarios, catálogo y facturación."
        }

        ap = softwareSystem "Reproductor del Cliente" "App de reproducción que solicita el manifiesto .m3u8 y ajusta dinámicamente la calidad según el ancho de banda del usuario."

        u -> s.landing "Sube video original (4K)"
        s.landing -> s.queue "Dispara evento (upload)"
        s.queue -> s.workers "Encola tarea de transcodificación"
        s.workers -> s.storage "Almacena fragmentos codificados (HLS/DASH)"
        s.storage -> s.cdn "Distribuye fragmentos a los edge servers"
        s.cdn -> ap "Sirve fragmentos y manifiesto con baja latencia"
        s.api -> s.cdn "Solicita/sirve manifiesto .m3u8"
        v -> s.api "Solicita reproducción (manifiesto)"
        s.api -> s.business "Valida acceso y catálogo"
    }

    views {

        systemContext s "Context-Diagram" {
            include *
            autolayout lr
        }

        container s "Container-Diagram" {
            include *
            autolayout lr
        }

        styles {

            element "Person" {
                shape person
            }

            element "Storage" {
                shape cylinder
            }

            element "MessageQueue" {
                shape roundedbox
            }

            element "Worker" {
                shape box
            }

            element "CDN" {
                shape cloud
            }

            element "Backend" {
                shape roundedbox
            }

            element "Software System" {
                color #1168bd
                stroke #1168bd
            }

            element "Container" {
                color #438dd5
                stroke #438dd5
            }

            relationship "Relationship" {
                thickness 2
            }
        }
    }

    configuration {
        scope softwaresystem
    }
}
