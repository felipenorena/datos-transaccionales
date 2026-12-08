package chat;

/**
 * Constantes del protocolo de aplicacion (texto plano, una instruccion por linea,
 * codificacion UTF-8) usado entre Cliente y Servidor.
 *
 * Cliente -> Servidor:  LOGIN nombre | LISTA | CHAT destino | MSG texto
 * Servidor -> Cliente:  OK texto | ERR texto | LISTA a,b,c | CHAT_INICIADO otro
 *                       | MSG emisor|texto | FIN otro | BYE
 */
public final class Protocolo {

    private Protocolo() { }

    /** Puerto TCP en el que escucha el servidor por defecto. */
    public static final int PUERTO_POR_DEFECTO = 59420;

    // Cliente -> Servidor
    public static final String LOGIN = "LOGIN";
    public static final String LISTA = "LISTA";
    public static final String CHAT = "CHAT";
    public static final String MSG = "MSG";

    // Servidor -> Cliente
    public static final String OK = "OK";
    public static final String ERR = "ERR";
    public static final String CHAT_INICIADO = "CHAT_INICIADO";
    public static final String FIN = "FIN";
    public static final String BYE = "BYE";

    /** Mensaje que cierra la conversacion y la sesion del usuario. */
    public static final String DESPEDIDA = "chao";

    /** Nombres validos: letras, numeros y guion bajo (1 a 20 caracteres). */
    public static final String REGEX_NOMBRE = "[A-Za-z0-9_]{1,20}";

    /** Separa el comando del resto de la linea. */
    public static String[] partir(String linea) {
        int i = linea.indexOf(' ');
        if (i < 0) {
            return new String[] { linea, "" };
        }
        return new String[] { linea.substring(0, i), linea.substring(i + 1).trim() };
    }
}
