package chat;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.io.PrintWriter;
import java.net.Socket;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;

/**
 * Pruebas de integracion: levanta el Servidor en un puerto libre y lo ejercita con
 * clientes TCP reales. Imprime una tabla de trazabilidad (caso, esperado, obtenido).
 * Ejecutar: java chat.PruebaIntegracion
 */
public class PruebaIntegracion {

    /** Cliente minimo para pruebas: envia lineas y lee lineas con tiempo limite. */
    static class Conexion implements AutoCloseable {
        final Socket socket;
        final BufferedReader in;
        final PrintWriter out;

        Conexion(int puerto) throws IOException {
            socket = new Socket("127.0.0.1", puerto);
            socket.setSoTimeout(2000);
            in = new BufferedReader(new InputStreamReader(socket.getInputStream(), StandardCharsets.UTF_8));
            out = new PrintWriter(new OutputStreamWriter(socket.getOutputStream(), StandardCharsets.UTF_8), true);
        }

        void enviar(String s) { out.println(s); }

        String leer() {
            try {
                return in.readLine();
            } catch (IOException e) {
                return "<sin respuesta>";
            }
        }

        @Override
        public void close() throws IOException { socket.close(); }
    }

    static final List<String[]> resultados = new ArrayList<>();
    static int fallos = 0;

    static void caso(String id, String descripcion, String esperado, String obtenido) {
        boolean ok = obtenido != null && obtenido.startsWith(esperado);
        if (!ok) {
            fallos++;
        }
        resultados.add(new String[] { id, descripcion, esperado, String.valueOf(obtenido), ok ? "OK" : "FALLO" });
    }

    public static void main(String[] args) throws Exception {
        List<String> log = new CopyOnWriteArrayList<>();
        Servidor servidor = new Servidor(0, log::add);
        servidor.iniciar();
        int puerto = servidor.getPuerto();
        Thread t = new Thread(servidor::atender);
        t.setDaemon(true);
        t.start();

        try (Conexion p1 = new Conexion(puerto); Conexion p2 = new Conexion(puerto); Conexion p3 = new Conexion(puerto)) {

            p1.enviar("LOGIN poli01");
            caso("P01", "Login valido de poli01", "OK Bienvenido poli01", p1.leer());
            caso("P02", "Lista inicial vacia para poli01", "LISTA ", p1.leer());

            p2.enviar("LOGIN poli02");
            p2.leer();
            caso("P03", "poli02 ve a poli01 conectado", "LISTA poli01", p2.leer());

            try (Conexion dup = new Conexion(puerto)) {
                dup.enviar("LOGIN POLI01");
                caso("P04", "Nombre duplicado (sin distinguir mayusculas) es rechazado", "ERR El nombre", dup.leer());
            }
            try (Conexion mal = new Conexion(puerto)) {
                mal.enviar("LOGIN no valido!");
                caso("P05", "Nombre con caracteres invalidos es rechazado", "ERR Nombre invalido", mal.leer());
            }
            try (Conexion sinLogin = new Conexion(puerto)) {
                sinLogin.enviar("MSG hola");
                caso("P06", "Enviar comandos sin LOGIN es rechazado", "ERR Debe identificarse", sinLogin.leer());
            }

            p3.enviar("LOGIN poli03");
            p3.leer();
            caso("P07", "poli03 ve a poli01 y poli02", "LISTA poli01,poli02", p3.leer());

            p1.enviar("MSG hola");
            caso("P08", "Mensaje sin iniciar chat es rechazado", "ERR No esta en una conversacion", p1.leer());

            p1.enviar("CHAT poli99");
            caso("P09", "Chat con usuario inexistente es rechazado", "ERR El usuario 'poli99' no esta conectado", p1.leer());

            p1.enviar("CHAT poli01");
            caso("P10", "Chat consigo mismo es rechazado", "ERR No puede chatear consigo mismo", p1.leer());

            p1.enviar("CHAT poli03");
            caso("P11", "poli01 inicia chat con poli03 (lado poli01)", "CHAT_INICIADO poli03", p1.leer());
            caso("P12", "poli03 es notificado del chat (lado poli03)", "CHAT_INICIADO poli01", p3.leer());

            p2.enviar("CHAT poli03");
            caso("P13", "Chat con usuario ocupado es rechazado", "ERR El usuario 'poli03' esta ocupado", p2.leer());

            p1.enviar("MSG Buenos dias Poli03");
            caso("P14", "Mensaje de poli01 llega a poli03", "MSG poli01|Buenos dias Poli03", p3.leer());
            p3.enviar("MSG Buenos dias Poli01");
            caso("P15", "Respuesta de poli03 llega a poli01 (bidireccional)", "MSG poli03|Buenos dias Poli01", p1.leer());
            p1.enviar("MSG Hoy vamos a ir a jugar?");
            caso("P16", "Segundo mensaje poli01 -> poli03", "MSG poli01|Hoy vamos a ir a jugar?", p3.leer());
            p3.enviar("MSG Si no llueve, nos vemos.");
            caso("P17", "Segundo mensaje poli03 -> poli01", "MSG poli03|Si no llueve, nos vemos.", p1.leer());

            p2.enviar("MSG poli02 no debe aparecer en la charla ajena");
            caso("P18", "Aislamiento: poli02 (sin chat) no interfiere", "ERR No esta en una conversacion", p2.leer());

            p3.enviar("MSG Chao");
            caso("P19", "poli03 envia 'Chao': poli01 lo recibe", "MSG poli03|Chao", p1.leer());
            caso("P20", "Servidor confirma cierre a poli03", "BYE", p3.leer());
            caso("P21", "poli01 es notificado de que poli03 abandono", "FIN poli03", p1.leer());
            caso("P22", "poli01 recibe la lista actualizada", "LISTA poli02", p1.leer());

            p1.enviar("LISTA");
            caso("P23", "poli03 ya no aparece en la lista", "LISTA poli02", p1.leer());

            p1.enviar("CHAT poli02");
            p1.leer();
            p2.leer();
            p2.enviar("MSG chao");
            caso("P24", "poli02 se despide estando en chat con poli01", "MSG poli02|chao", p1.leer());
            p1.enviar("MSG chao");
            caso("P25", "poli01 se despide y el servidor responde BYE", "BYE", findBye(p1));
        }

        Thread.sleep(300);
        servidor.detener();

        // ---- Reporte ----
        System.out.println("TRAZABILIDAD DE PRUEBAS (puerto de prueba " + puerto + ")");
        System.out.printf("%-4s | %-58s | %-6s%n", "ID", "Descripcion", "Result");
        System.out.println("-----+------------------------------------------------------------+-------");
        for (String[] r : resultados) {
            System.out.printf("%-4s | %-58s | %-6s%n", r[0], r[1], r[4]);
        }
        System.out.println();
        System.out.println("Detalle (esperado -> obtenido):");
        for (String[] r : resultados) {
            System.out.println(r[0] + "  esperado: " + r[2] + "  |  obtenido: " + r[3]);
        }
        System.out.println();
        System.out.println("LOG DEL SERVIDOR:");
        log.forEach(System.out::println);
        System.out.println();
        System.out.println("Casos: " + resultados.size() + "  Fallos: " + fallos);
        System.exit(fallos == 0 ? 0 : 1);
    }

    private static String findBye(Conexion c) {
        for (int i = 0; i < 4; i++) {
            String l = c.leer();
            if (l == null || l.startsWith("BYE")) {
                return l;
            }
        }
        return "<no llego BYE>";
    }
}
