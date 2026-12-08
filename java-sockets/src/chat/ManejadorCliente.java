package chat;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.io.PrintWriter;
import java.net.Socket;
import java.nio.charset.StandardCharsets;

/**
 * Atiende a un unico cliente en su propio hilo: autentica el nombre, interpreta
 * los comandos del protocolo y retransmite mensajes a la pareja de chat.
 */
class ManejadorCliente implements Runnable {

    private final Socket socket;
    private final Servidor servidor;
    private BufferedReader entrada;
    private PrintWriter salida;
    private volatile String nombre;
    private volatile ManejadorCliente pareja;

    ManejadorCliente(Socket socket, Servidor servidor) {
        this.socket = socket;
        this.servidor = servidor;
    }

    String getNombre() { return nombre; }
    ManejadorCliente getPareja() { return pareja; }
    void setPareja(ManejadorCliente p) { this.pareja = p; }

    /** Envia una linea al cliente (PrintWriter.println es seguro entre hilos). */
    void enviar(String linea) {
        PrintWriter w = salida;
        if (w != null) {
            w.println(linea);
        }
    }

    @Override
    public void run() {
        try (Socket s = socket) {
            entrada = new BufferedReader(new InputStreamReader(s.getInputStream(), StandardCharsets.UTF_8));
            salida = new PrintWriter(new OutputStreamWriter(s.getOutputStream(), StandardCharsets.UTF_8), true);

            if (!autenticar()) {
                return;
            }
            enviar(Protocolo.LISTA + " " + servidor.listaUsuarios(nombre));

            String linea;
            while ((linea = entrada.readLine()) != null) {
                if (!procesar(linea.trim())) {
                    break;
                }
            }
        } catch (IOException e) {
            servidor.log("Conexion perdida con " + (nombre != null ? nombre : "cliente sin registrar"));
        } finally {
            servidor.retirar(this);
        }
    }

    /** Primer mensaje obligatorio: LOGIN nombre. */
    private boolean autenticar() throws IOException {
        String linea = entrada.readLine();
        if (linea == null) {
            return false;
        }
        String[] p = Protocolo.partir(linea.trim());
        if (!p[0].equals(Protocolo.LOGIN)) {
            enviar(Protocolo.ERR + " Debe identificarse primero con LOGIN");
            return false;
        }
        String motivo = servidor.registrar(p[1], this);
        if (motivo != null) {
            enviar(Protocolo.ERR + " " + motivo);
            return false;
        }
        nombre = p[1];
        enviar(Protocolo.OK + " Bienvenido " + nombre);
        return true;
    }

    /** Devuelve false cuando la sesion debe terminar. */
    private boolean procesar(String linea) {
        if (linea.isEmpty()) {
            return true;
        }
        String[] p = Protocolo.partir(linea);
        switch (p[0]) {
            case Protocolo.LISTA:
                enviar(Protocolo.LISTA + " " + servidor.listaUsuarios(nombre));
                return true;
            case Protocolo.CHAT:
                String error = servidor.iniciarChat(this, p[1]);
                if (error != null) {
                    enviar(Protocolo.ERR + " " + error);
                }
                return true;
            case Protocolo.MSG:
                return procesarMensaje(p[1]);
            default:
                enviar(Protocolo.ERR + " Comando desconocido: " + p[0]);
                return true;
        }
    }

    private boolean procesarMensaje(String texto) {
        ManejadorCliente destino = pareja;
        if (destino != null) {
            destino.enviar(Protocolo.MSG + " " + nombre + "|" + texto);
        } else if (!texto.equalsIgnoreCase(Protocolo.DESPEDIDA)) {
            enviar(Protocolo.ERR + " No esta en una conversacion. Use /chat <usuario>");
            return true;
        }
        if (texto.equalsIgnoreCase(Protocolo.DESPEDIDA)) {
            enviar(Protocolo.BYE);
            return false; // el finally de run() marca al usuario como abandonado
        }
        return true;
    }
}
