package chat;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.io.PrintStream;
import java.io.PrintWriter;
import java.net.Socket;
import java.nio.charset.StandardCharsets;

/**
 * Cliente de consola del chat. Uso: java chat.Cliente [ip] [puerto] [nombre]
 * Si faltan argumentos los solicita por teclado (equivalente a la ventana de la Figura 3).
 *
 * Comandos: /lista, /chat usuario, /ayuda; cualquier otro texto se envia a la pareja
 * de chat. Escribir "chao" termina la conversacion y la sesion.
 */
public class Cliente {

    private final PrintStream pantalla = new PrintStream(System.out, true, StandardCharsets.UTF_8);
    private final String nombre;
    private PrintWriter salida;
    private volatile boolean enChat;

    public Cliente(String nombre) {
        this.nombre = nombre;
    }

    public static void main(String[] args) throws IOException {
        BufferedReader teclado = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.UTF_8));
        PrintStream out = new PrintStream(System.out, true, StandardCharsets.UTF_8);

        String ip = args.length > 0 ? args[0] : preguntar(teclado, out, "IP del Servidor: ");
        int puerto = Integer.parseInt(args.length > 1 ? args[1] : preguntar(teclado, out, "Puerto de la conexion: "));
        String nombre = args.length > 2 ? args[2] : preguntar(teclado, out, "Escriba su nombre: ");

        new Cliente(nombre).ejecutar(ip, puerto, teclado);
    }

    private static String preguntar(BufferedReader teclado, PrintStream out, String texto) throws IOException {
        out.print(texto);
        String r = teclado.readLine();
        return r == null ? "" : r.trim();
    }

    public void ejecutar(String ip, int puerto, BufferedReader teclado) throws IOException {
        try (Socket socket = new Socket(ip, puerto)) {
            BufferedReader entrada = new BufferedReader(new InputStreamReader(socket.getInputStream(), StandardCharsets.UTF_8));
            salida = new PrintWriter(new OutputStreamWriter(socket.getOutputStream(), StandardCharsets.UTF_8), true);

            salida.println(Protocolo.LOGIN + " " + nombre);
            String respuesta = entrada.readLine();
            if (respuesta == null || !respuesta.startsWith(Protocolo.OK)) {
                pantalla.println("No fue posible conectarse: "
                        + (respuesta == null ? "el servidor cerro la conexion" : respuesta.substring(Protocolo.ERR.length()).trim()));
                return;
            }
            pantalla.println("Conectado a " + ip + ":" + puerto + " como " + nombre + ". Escriba /ayuda para ver los comandos.");

            Thread lector = new Thread(() -> escucharServidor(entrada), "lector-servidor");
            lector.start();

            String linea;
            while ((linea = teclado.readLine()) != null && lector.isAlive()) {
                linea = linea.trim();
                if (linea.isEmpty()) {
                    continue;
                }
                if (!procesarEntrada(linea)) {
                    break;
                }
            }
            if (lector.isAlive()) {          // fin de la entrada (Ctrl+D / Ctrl+Z): salir limpiamente
                salida.println(Protocolo.MSG + " " + Protocolo.DESPEDIDA);
            }
            try {
                lector.join(3000);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        }
    }

    /** Devuelve false si el usuario pidio salir. */
    private boolean procesarEntrada(String linea) {
        if (linea.equalsIgnoreCase("/ayuda")) {
            pantalla.println("/lista         muestra los usuarios conectados\n"
                    + "/chat usuario  inicia una conversacion con ese usuario\n"
                    + "chao           termina la conversacion y cierra la sesion");
        } else if (linea.equalsIgnoreCase("/lista")) {
            salida.println(Protocolo.LISTA);
        } else if (linea.toLowerCase().startsWith("/chat ")) {
            salida.println(Protocolo.CHAT + " " + linea.substring(6).trim());
        } else {
            if (enChat) {
                pantalla.println(nombre + "--> " + linea);   // eco local, como en la Figura 5
            }
            salida.println(Protocolo.MSG + " " + linea);
            if (linea.equalsIgnoreCase(Protocolo.DESPEDIDA)) {
                return false;
            }
        }
        return true;
    }

    /** Hilo que imprime todo lo que llega del servidor. */
    private void escucharServidor(BufferedReader entrada) {
        try {
            String linea;
            while ((linea = entrada.readLine()) != null) {
                String[] p = Protocolo.partir(linea);
                switch (p[0]) {
                    case Protocolo.LISTA:
                        pantalla.println(p[1].isEmpty()
                                ? "[Usuarios conectados] (ninguno mas por ahora)"
                                : "[Usuarios conectados] " + p[1].replace(",", ", "));
                        break;
                    case Protocolo.CHAT_INICIADO:
                        enChat = true;
                        pantalla.println("*** Conversacion iniciada con " + p[1] + ". Escriba su mensaje (chao para salir).");
                        break;
                    case Protocolo.MSG:
                        int i = p[1].indexOf('|');
                        pantalla.println(p[1].substring(0, i) + "--> " + p[1].substring(i + 1));
                        break;
                    case Protocolo.FIN:
                        enChat = false;
                        pantalla.println("*** " + p[1] + " abandono el chat. Use /lista y /chat para hablar con alguien mas.");
                        break;
                    case Protocolo.ERR:
                        pantalla.println("[Error] " + p[1]);
                        break;
                    case Protocolo.BYE:
                        pantalla.println("*** Sesion finalizada.");
                        return;
                    default:
                        pantalla.println(linea);
                }
            }
            pantalla.println("*** El servidor cerro la conexion.");
        } catch (IOException e) {
            pantalla.println("*** Conexion perdida: " + e.getMessage());
        }
    }
}
