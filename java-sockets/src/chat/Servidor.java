package chat;

import java.io.IOException;
import java.net.ServerSocket;
import java.net.Socket;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.function.Consumer;

/**
 * Servidor del chat bidireccional. Acepta conexiones TCP, registra a los usuarios
 * conectados y retransmite los mensajes entre las parejas de chat.
 * Cada cliente es atendido por un hilo propio (ManejadorCliente).
 */
public class Servidor {

    private final int puertoSolicitado;
    private final Consumer<String> registro;
    private final Map<String, ManejadorCliente> usuarios = new ConcurrentHashMap<>();
    private final ExecutorService hilos = Executors.newCachedThreadPool();
    private final Object candado = new Object();
    private volatile boolean activo;
    private ServerSocket serverSocket;

    public Servidor(int puerto, Consumer<String> registro) {
        this.puertoSolicitado = puerto;
        this.registro = registro;
    }

    /** Abre el puerto (si es 0 el sistema elige uno libre) y deja el servidor listo. */
    public void iniciar() throws IOException {
        serverSocket = new ServerSocket(puertoSolicitado);
        activo = true;
        log("Servidor iniciado y contestando OK");
    }

    public int getPuerto() {
        return serverSocket.getLocalPort();
    }

    /** Bucle principal: espera clientes y lanza un hilo por cada conexion. */
    public void atender() {
        while (activo) {
            try {
                Socket socket = serverSocket.accept();
                hilos.execute(new ManejadorCliente(socket, this));
            } catch (IOException e) {
                if (activo) {
                    log("Error aceptando conexion: " + e.getMessage());
                }
            }
        }
    }

    public void detener() {
        activo = false;
        try {
            serverSocket.close();
        } catch (IOException ignorado) {
            // se esta cerrando
        }
        hilos.shutdownNow();
    }

    void log(String texto) {
        synchronized (registro) {
            registro.accept(texto);
        }
    }

    // ---- operaciones sobre el estado compartido (protegidas con candado) ----

    /** Registra al usuario. Devuelve null si fue aceptado o el motivo del rechazo. */
    String registrar(String nombre, ManejadorCliente manejador) {
        if (!nombre.matches(Protocolo.REGEX_NOMBRE)) {
            return "Nombre invalido: use letras, numeros o _ (maximo 20)";
        }
        synchronized (candado) {
            if (usuarios.putIfAbsent(nombre.toLowerCase(), manejador) != null) {
                return "El nombre '" + nombre + "' ya esta en uso";
            }
        }
        log("Usuario \"" + nombre + "\" conectado");
        return null;
    }

    /** Lista de usuarios conectados, sin incluir a quien la solicita. */
    String listaUsuarios(String excluir) {
        List<String> nombres = new ArrayList<>();
        for (ManejadorCliente m : usuarios.values()) {
            if (!m.getNombre().equalsIgnoreCase(excluir)) {
                nombres.add(m.getNombre() + (m.getPareja() != null ? "(ocupado)" : ""));
            }
        }
        Collections.sort(nombres);
        return String.join(",", nombres);
    }

    /** Empareja a solicitante y destino. Devuelve null si tuvo exito o el motivo del error. */
    String iniciarChat(ManejadorCliente solicitante, String destino) {
        synchronized (candado) {
            if (solicitante.getPareja() != null) {
                return "Ya esta conversando con " + solicitante.getPareja().getNombre()
                        + ". Escriba chao para salir";
            }
            ManejadorCliente otro = usuarios.get(destino.toLowerCase());
            if (otro == null) {
                return "El usuario '" + destino + "' no esta conectado";
            }
            if (otro == solicitante) {
                return "No puede chatear consigo mismo";
            }
            if (otro.getPareja() != null) {
                return "El usuario '" + otro.getNombre() + "' esta ocupado en otra conversacion";
            }
            solicitante.setPareja(otro);
            otro.setPareja(solicitante);
            solicitante.enviar(Protocolo.CHAT_INICIADO + " " + otro.getNombre());
            otro.enviar(Protocolo.CHAT_INICIADO + " " + solicitante.getNombre());
        }
        log("Chat iniciado: \"" + solicitante.getNombre() + "\" <-> \"" + destino + "\"");
        return null;
    }

    /** Marca al usuario como retirado, libera a su pareja y lo registra en el log. */
    void retirar(ManejadorCliente m) {
        if (m.getNombre() == null) {
            return; // nunca llego a registrarse
        }
        ManejadorCliente pareja;
        synchronized (candado) {
            if (!usuarios.remove(m.getNombre().toLowerCase(), m)) {
                return; // ya habia sido retirado
            }
            pareja = m.getPareja();
            m.setPareja(null);
            if (pareja != null) {
                pareja.setPareja(null);
                pareja.enviar(Protocolo.FIN + " " + m.getNombre());
                pareja.enviar(Protocolo.LISTA + " " + listaUsuarios(pareja.getNombre()));
            }
        }
        log("El usuario \"" + m.getNombre() + "\" abandono");
    }

    public static void main(String[] args) throws IOException {
        int puerto = args.length > 0 ? Integer.parseInt(args[0]) : Protocolo.PUERTO_POR_DEFECTO;
        Servidor s = new Servidor(puerto, System.out::println);
        s.iniciar();
        s.atender();
    }
}
