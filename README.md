# Cliente y servidor HTTP con sockets
Aplicación de consola construida con Dart para realizar peticiones y respuestas HTTP (simuladas) y enviarlas a través de Sockets.

## Características

### Cliente (socket-client)
* Soporta las peticiones GET y POST
* Para las peticiones POST es posible enviar archivos .html, css. y .js
* Ofrece una interfaz de consola sencilla para configurar la petición y evitar escirbir la petición directamente, lo que reduce la generación de errores.

### Servidor (socket-server)
* Procesa las peticiones enviadas por el cliente
* Muestra en la consola los clientes que se conectan y las peticiones que van llegando.

### Librería auxiliar (socket-http)
* Contiene las clases necesarias para crear las peticiones HTTP y las respuestas HTTP que se usan en el cliente y servidor.
* Es una librería propia que no utiliza liberías externas de HTTP o similares.

## Instalación y ejecución de la aplicación

1. Ejecutar el servidor
    ```bash
    cd socket-server/
    dart run
    ```
2. Ejecutar el cliente.
    ```bash
    cd socket-client/
    dart run
    ```
3. Realizar la petición HTTP a través de la interfaz de consola del cliente.
    
    * Ejemplo de petición GET   
    ![alt text](get_request_example.png)

    * Ejemplo de petición POST
    ![alt text](post_request_exampel.png)