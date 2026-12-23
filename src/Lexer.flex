import java_cup.runtime.Symbol;

%%

// Configuracion del analizador lexico.
// Habilita la compatibilidad con CUP, caracteres Unicode
// y el seguimiento de lineas y columnas.
%public
%class Lexer
%unicode
%cup
%line
%column

// Estado exclusivo para la recuperacion de errores lexicos.
%xstate PANICO

%{

    private int cantidadErrores = 0;

    /**
     * Genera un token a partir del lexema reconocido.
     *
     * Entrada: identificador del terminal definido en sym.
     * Salida: objeto Symbol con tipo, lexema, linea y columna.
     * Restriccion: el lexema debe haber sido reconocido
     * previamente por una regla lexica.
     */
    private Symbol token(int tipo) {
        return new Symbol(
            tipo,
            yyline + 1,
            yycolumn + 1,
            yytext()
        );
    }

    /**
     * Reporta un error lexico y activa el modo panico.
     *
     * Entrada: mensaje descriptivo del error.
     * Salida: reporte del error con su ubicacion.
     * Efectos: incrementa el contador de errores y
     * cambia el estado lexico a PANICO.
     */
    private void errorLexico(String mensaje) {
        cantidadErrores++;

        System.err.printf(
            "Error lexico en linea %d, columna %d: %s [%s]%n",
            yyline + 1,
            yycolumn + 1,
            mensaje,
            yytext()
        );

        yybegin(PANICO);
    }

    /**
     * Retorna la cantidad acumulada de errores lexicos
     * detectados durante el procesamiento del archivo fuente.
     *
     * Entrada: ninguna.
     * Salida: cantidad de errores detectados.
     */
    public int getCantidadErrores() {
        return cantidadErrores;
    }

%}

// Definiciones regulares para espacios y saltos de linea.
// Se contemplan los formatos de salto de linea LF, CRLF y CR.
SaltoLinea = \r\n|\r|\n
Espacio = [ \t\f]+

%%

// Estado de analisis normal.
// Reconoce los lexemas y retorna sus tokens correspondientes.
// Ante un caracter no reconocido, activa el modo panico.
<YYINITIAL> {

    // Operadores aritmeticos.
    // Reconoce los operadores unarios y binarios
    // establecidos en la especificacion del lenguaje.
    "++"  { return token(sym.INCREMENTO); }
    "--"  { return token(sym.DECREMENTO); }
    "//"  { return token(sym.DIVISION_ENTERA); }
    "+"   { return token(sym.SUMA); }
    "-"   { return token(sym.RESTA); }
    "*"   { return token(sym.MULTIPLICACION); }
    "/"   { return token(sym.DIVISION); }
    "mod" { return token(sym.MODULO); }
    "pot" { return token(sym.POTENCIA); }

    // Operadores relacionales.
    // Retorna el token correspondiente a cada operador
    // de comparacion definido en el lenguaje.
    "<="  { return token(sym.MENOR_IGUAL); }
    ">="  { return token(sym.MAYOR_IGUAL); }
    "!="  { return token(sym.DIFERENTE); }
    "<"   { return token(sym.MENOR); }
    ">"   { return token(sym.MAYOR); }
    "="   { return token(sym.IGUAL); }

    // Operadores logicos.
    // Reconoce los simbolos Unicode definidos para
    // conjuncion, disyuncion y negacion.
    "λ" { return token(sym.AND); }
    "θ" { return token(sym.OR); }
    "Σ" { return token(sym.NOT); }

    // Delimitadores y simbolos especiales.
    // Reconoce los caracteres establecidos en el Anexo I.
    // La validacion de su orden corresponde al analisis sintactico.
    "Ͱ" { return token(sym.ASIGNACION); }
    "¿" { return token(sym.BLOQUE_ABRE); }
    "?" { return token(sym.BLOQUE_CIERRA); }
    "є" { return token(sym.PARENTESIS_ABRE); }
    "э" { return token(sym.PARENTESIS_CIERRA); }
    "ʃ" { return token(sym.CORCHETE_ABRE); }
    "ʅ" { return token(sym.CORCHETE_CIERRA); }
    "»" { return token(sym.FINEXPR); }
    "," { return token(sym.COMA); }

    // Consume espacios y saltos de linea sin generar tokens.
    {Espacio}|{SaltoLinea} { }

    // Regla de deteccion de errores lexicos.
    // Se aplica cuando ninguna de las reglas anteriores
    // reconoce el caracter de entrada.
    [^] { errorLexico("Caracter no reconocido"); }
}

// Estado exclusivo de recuperacion de errores lexicos.
// Descarta los caracteres restantes de la linea sin generar tokens.
// Al encontrar un salto de linea, retorna al estado YYINITIAL.
<PANICO> {

    // Descarta el contenido restante de la linea.
    [^\r\n]+ { }

    // Finaliza la recuperacion y reanuda el analisis normal.
    {SaltoLinea} { yybegin(YYINITIAL); }
}