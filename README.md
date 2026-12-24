# Laboratorio 3 · Microservicios y nube

**Fidel Toro · ID 8 · Reto 09 · ATI II · Universidad Central de Venezuela**

El laboratorio anterior exponía un saludo desde un único JAR. Aquí la petición
entra por Spring Cloud Gateway, que consulta el registro de Eureka y reenvía
la solicitud a una instancia de Greeting. El saludo identifica el puerto que
recibió la petición dentro de la red de Docker.

## Recorrido de la petición

| Componente | Puerto | Función |
| --- | --- | --- |
| Eureka Server | 8761 | Mantiene el registro de instancias y su estado. |
| Gateway Service | 7000 | Recibe `GET /greeting-service/greet` y quita el primer segmento. |
| Greeting Microservice | 8001 interno | Atiende `GET /greet` y devuelve `Hello from port: 8001`. |

El controlador obtiene el puerto de la petición y lo pasa a la implementación
de `GreetingService`. El número no está escrito en el mensaje. La prueba
unitaria usa el puerto 9123 para detectar un valor fijo.

## Ejecución desde PowerShell

Se necesita JDK 21 con JAVA_HOME configurado, Docker Desktop en modo Linux
con Compose y acceso a Internet para la primera descarga de dependencias.

```powershell
git clone --branch master https://github.com/fidelgtc/ATI2-2026-8-Reto09.git
Set-Location ATI2-2026-8-Reto09
.\mvnw.cmd clean install
docker compose config --quiet
docker compose up -d --build
docker compose ps
.\smoke-test.ps1
```

En Linux o macOS se usa `./mvnw clean install`. Cada Dockerfile copia el JAR
de su propio directorio `target/`, por lo que la compilación debe terminar
antes de construir las imágenes. El script espera hasta cuatro minutos a que
el registro se propague. También se puede comprobar con el navegador.

1. Abrir [Eureka](http://localhost:8761/) y buscar GATEWAY-SERVICE y GREETING-MICROSERVICE en estado UP.
2. Abrir [el saludo](http://localhost:7000/greeting-service/greet) y comprobar el puerto 8001.
3. Ejecutar `docker compose ps`. Solo 8761 y 7000 deben tener un puerto publicado en el equipo.
4. Consultar `docker compose logs --tail 50` si hay errores. Al terminar, ejecutar `docker compose down`.

## Decisiones sobre la guía

- El título y el contenido corresponden al laboratorio 3, aunque algunos ejemplos dicen Lab4. Se conserva la identificación del reto 09 y la rama única `master`. Para este curso se eligió GitHub con el año 2026. La guía menciona GitLab y 2025.
- Se mantienen Java 21 y Spring Boot 3.4.5 del laboratorio anterior. Se usa Spring Cloud 2024.0.1 y un proyecto Maven con tres módulos ejecutables. El despliegue es local con Docker Compose.
- Se usó el puerto 7000 de la verificación final. El nombre genérico MI-SERVICIO se sustituyó por `lb://greeting-microservice`. El filtro StripPrefix elimina `/greeting-service` antes de llegar al controlador.
- Dentro de Compose, el cliente consulta `http://eureka-server:8761/eureka/`. Allí localhost apuntaría al propio contenedor. Fuera de Docker, las propiedades admiten Eureka en localhost por defecto.

## Preguntas de la guía

### ¿Cómo cambia la estructura al pasar de Gradle a Maven?

Ambos proyectos usan `src/main/java`, `src/main/resources` y `src/test/java`.
En el laboratorio 2, Gradle dejaba el JAR en `build/libs/`. Aquí cada módulo
tiene un `pom.xml` y genera su JAR en `target/`. El POM raíz agrupa los tres
módulos y centraliza versiones. Maven Wrapper cumple el mismo papel que
Gradle Wrapper al fijar la distribución que descarga el proyecto.

### ¿Qué cambia en la declaración de dependencias?

Maven declara coordenadas y ámbitos en XML. Por ejemplo, el ámbito `test`
limita JUnit a las pruebas. Gradle usa configuraciones como `implementation`
y `testImplementation` en un script Groovy o Kotlin. En Maven el BOM de Spring
Cloud permite compartir las versiones entre módulos sin repetirlas.

### ¿Cómo validar la configuración y localizar los servicios?

`docker compose config` valida y resuelve el archivo de despliegue. Los logs
permiten comprobar los puertos de arranque. Eureka indica qué instancias
se registraron y dónde se encuentran. Una petición al gateway verifica
además que la ruta y el controlador funcionen juntos.

### ¿Cómo mantener el enrutamiento y controlar lo que se expone?

El gateway busca el nombre lógico en el registro y el balanceador elige
una instancia. Si cambia su dirección, el cliente actualiza su copia del
registro. Compose publica solo dos puertos en la interfaz de bucle local.
La instrucción EXPOSE del microservicio documenta el puerto interno y no
crea una publicación en el equipo.

### ¿Cómo detectar y limitar fallos?

Los latidos de Eureka ayudan a detectar instancias perdidas, pero el registro
puede tardar en reflejar una caída. El estado UP tampoco garantiza una
respuesta correcta en cada ruta. Por eso se prueba el saludo completo.
Con una sola instancia, una caída interrumpe el servicio. Para reducir
ese riesgo se podrían añadir réplicas, límites de espera y un cortacircuitos.

## Conclusiones y aplicación al proyecto familiar

El navegador conoce una ruta estable aunque el destino esté en otro contenedor.
Eureka resuelve la ubicación, Gateway adapta la ruta y Docker Compose reproduce
la red. El costo frente al laboratorio 2 es coordinar tres procesos y esperar
a que las instancias se descubran al arrancar.

En la aplicación familiar, Vue podría solicitar la lista de compras y marcar
un producto como comprado mediante la misma entrada. Un servicio de compras
validaría la pertenencia al hogar y conservaría las cantidades y el estado.
Si el módulo de tareas se desplegara aparte, su actualización podría hacerse
sin cambiar la URL de compras. Para el alcance actual convendría separar
servicios solo si esa independencia compensa el trabajo adicional de operación.

## TODO · Mejoras propuestas para la práctica

- Unificar el año, el número de laboratorio y la plataforma de entrega en toda la guía.
- Añadir una prueba de caída y recuperación que mida cuánto tarda el gateway en volver a responder.
- Incorporar comprobaciones de disponibilidad en Compose y ensayar dos instancias con identificadores distintos.

## Evidencias de ejecución

Durante el arranque, la ruta devolvió temporalmente HTTP 503 mientras el
gateway aún no disponía de una instancia. Después de la actualización del
registro se obtuvo HTTP 200 con el saludo esperado. El puerto 8001 permaneció
dentro de la red de Compose.

- [Compilación, servicios y respuestas HTTP](evidencias/verificacion.txt)
- [Panel de Eureka con las dos instancias UP](evidencias/eureka.png)
- [Respuesta del gateway](evidencias/gateway.png)
- [README abierto en VS Code](evidencias/ide.png)
