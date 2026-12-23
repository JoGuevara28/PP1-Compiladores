import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.nio.charset.MalformedInputException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

import java_cup.runtime.Symbol;

/**
 * Programa principal del analizador lexico.
 * Lee un archivo fuente y escribe en otro archivo los tokens encontrados.
 */
public class Main {

    private static final String SALIDA_POR_DEFECTO = "tokens.txt";
    private static final String FORMATO = "%-20s %-30s %-8s %-8s%n";

    // Objetivo: iniciar el programa y mostrar el resumen del analisis.
    // Entrada: args[0] archivo fuente, args[1] archivo de salida (opcional).
    // Salida: archivo de tokens y resumen en consola.
    // Restriccion: el archivo fuente debe existir y estar en UTF-8.
    public static void main(String[] args) {
        if (args.length < 1 || args.length > 2) {
            System.err.println("Uso: java Main <archivo fuente> [archivo de salida]");
            System.exit(1);
        }

        Path fuente = Paths.get(args[0]);
        Path salida = Paths.get(args.length == 2 ? args[1] : SALIDA_POR_DEFECTO);

        if (!Files.isRegularFile(fuente)) {
            System.err.println("No se encontro el archivo fuente: " + fuente);
            System.exit(1);
        }

        // Evita borrar el programa fuente al escribir los tokens
        if (fuente.toAbsolutePath().normalize().equals(salida.toAbsolutePath().normalize())) {
            System.err.println("El archivo de salida no puede ser el mismo archivo fuente.");
            System.exit(1);
        }

        try {
            analizar(fuente, salida);
        } catch (MalformedInputException e) {
            System.err.println("El archivo fuente no esta guardado en UTF-8.");
            System.exit(1);
        } catch (IOException e) {
            System.err.println("Error al leer o escribir archivos: " + e.getMessage());
            System.exit(1);
        }
    }

    // Objetivo: pedir los tokens al lexer uno por uno y escribirlos.
    // Entrada: fuente, archivo a analizar; salida, archivo de tokens.
    // Salida: ninguna, escribe el archivo y el resumen en consola.
    // Restriccion: se detiene cuando el lexer retorna EOF.
    private static void analizar(Path fuente, Path salida) throws IOException {
        int cantidadTokens = 0;

        try (BufferedReader lector = Files.newBufferedReader(fuente, StandardCharsets.UTF_8);
             PrintWriter escritor = new PrintWriter(
                 Files.newBufferedWriter(salida, StandardCharsets.UTF_8))) {

            Lexer lexer = new Lexer(lector);
            escritor.printf(FORMATO, "TIPO", "LEXEMA", "LINEA", "COLUMNA");

            Symbol token = lexer.next_token();
            while (token.sym != sym.EOF) {
                // El lexer guarda la linea en left y la columna en right
                escritor.printf(FORMATO,
                    sym.terminalNames[token.sym], token.value, token.left, token.right);
                cantidadTokens++;
                token = lexer.next_token();
            }

            // PrintWriter no lanza excepciones, por eso se revisa aparte
            if (escritor.checkError()) {
                throw new IOException("no se pudo escribir " + salida);
            }

            System.out.println("Tokens encontrados: " + cantidadTokens);
            System.out.println("Errores lexicos: " + lexer.getCantidadErrores());
            System.out.println("Tokens guardados en: " + salida);
        }
    }
}