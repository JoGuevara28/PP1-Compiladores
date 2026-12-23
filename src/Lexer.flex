import java_cup.runtime.Symbol;

%%

// Configuracion del analizador lexico
%public
%class Lexer
%unicode
%cup
%line
%column
%xstate PANICO

%{

    private int cantidadErrores = 0;

    // Objetivo: generar un token conservando el lexema y su ubicacion.
    // Entrada: tipo, constante de la clase sym.
    // Salida: Symbol con tipo, linea, columna y lexema.
    // Restriccion: linea y columna se cuentan desde 1.
    private Symbol token(int tipo) {
        return new Symbol(
            tipo,
            yyline + 1,
            yycolumn + 1,
            yytext()
        );
    }

    // Objetivo: reportar un error lexico y activar el modo panico.
    // Entrada: mensaje, descripcion del error.
    // Salida: ninguna, imprime el error en System.err.
    // Restriccion: el resto de la linea se descarta.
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

    // Objetivo: consultar cuantos errores lexicos se detectaron.
    // Entrada: ninguna.
    // Salida: cantidad de errores.
    public int getCantidadErrores() {
        return cantidadErrores;
    }

%}

// Definiciones regulares
SaltoLinea = \r\n|\r|\n
Espacio = [ \t\f]+

Letra = [a-zA-Z_]
Digito = [0-9]
Identificador = {Letra}({Letra}|{Digito})*

Entero = {Digito}+
Flotante = {Digito}+ "." {Digito}+

// Un solo caracter entre comillas simples
Caracter = "'" [^'\r\n] "'"

// Cero o mas caracteres entre comillas dobles, en una sola linea
Cadena = \" [^\"\r\n]* \"

// Desde | hasta el final de la linea
ComentarioLinea = "|" [^\r\n]*

// Desde ¡ hasta el primer !, puede abarcar varias lineas
ComentarioBloque = "¡" [^!]* "!"

%%

<YYINITIAL> {

    // Palabras reservadas
    "glob"    { return token(sym.GLOB); }
    "loc"     { return token(sym.LOC); }
    "gift"    { return token(sym.GIFT); }
    "coal"    { return token(sym.COAL); }
    "navidad" { return token(sym.NAVIDAD); }
    "if"      { return token(sym.IF); }
    "elif"    { return token(sym.ELIF); }
    "else"    { return token(sym.ELSE); }
    "loop"    { return token(sym.LOOP); }
    "exit"    { return token(sym.EXIT); }
    "when"    { return token(sym.WHEN); }
    "end"     { return token(sym.END); }
    "switch"  { return token(sym.SWITCH); }
    "return"  { return token(sym.RETURN); }
    "break"   { return token(sym.BREAK); }
    "show"    { return token(sym.SHOW); }
    "get"     { return token(sym.GET); }

    // Tipos de datos
    "int"     { return token(sym.TIPO_INT); }
    "float"   { return token(sym.TIPO_FLOAT); }
    "bool"    { return token(sym.TIPO_BOOL); }
    "char"    { return token(sym.TIPO_CHAR); }
    "string"  { return token(sym.TIPO_STRING); }

    // Literales booleanos
    "true"    { return token(sym.BOOL_LITERAL); }
    "false"   { return token(sym.BOOL_LITERAL); }

    // Operadores aritmeticos
    "++"  { return token(sym.INCREMENTO); }
    "--"  { return token(sym.DECREMENTO); }
    "//"  { return token(sym.DIVISION_ENTERA); }
    "+"   { return token(sym.SUMA); }
    "-"   { return token(sym.RESTA); }
    "*"   { return token(sym.MULTIPLICACION); }
    "/"   { return token(sym.DIVISION); }
    "mod" { return token(sym.MODULO); }
    "pot" { return token(sym.POTENCIA); }

    // Identificadores: van despues de todas las palabras reservadas,
    // porque si dos reglas calzan con el mismo texto gana la primera
    {Identificador} { return token(sym.ID); }

    // Literales numericos, de caracter y de cadena
    {Flotante} { return token(sym.FLOAT); }
    {Entero}   { return token(sym.NUM); }
    {Caracter} { return token(sym.CHAR_LITERAL); }
    {Cadena}   { return token(sym.STRING_LITERAL); }

    // Operadores relacionales
    "<="  { return token(sym.MENOR_IGUAL); }
    ">="  { return token(sym.MAYOR_IGUAL); }
    "!="  { return token(sym.DIFERENTE); }
    "<"   { return token(sym.MENOR); }
    ">"   { return token(sym.MAYOR); }
    "="   { return token(sym.IGUAL); }

    // Operadores logicos
    "λ" { return token(sym.AND); }
    "θ" { return token(sym.OR); }
    "Σ" { return token(sym.NOT); }

    // Delimitadores y simbolos especiales
    "Ͱ" { return token(sym.ASIGNACION); }
    "¿" { return token(sym.BLOQUE_ABRE); }
    "?" { return token(sym.BLOQUE_CIERRA); }
    "є" { return token(sym.PARENTESIS_ABRE); }
    "э" { return token(sym.PARENTESIS_CIERRA); }
    "ʃ" { return token(sym.CORCHETE_ABRE); }
    "ʅ" { return token(sym.CORCHETE_CIERRA); }
    "»" { return token(sym.FINEXPR); }
    "," { return token(sym.COMA); }

    // Ignorar comentarios
    {ComentarioLinea}|{ComentarioBloque} { }

    // Ignorar espacios y saltos de linea
    {Espacio}|{SaltoLinea} { }

    // Detectar literales y comentarios sin cerrar
    \"  { errorLexico("Cadena sin cerrar"); }
    "'" { errorLexico("Caracter mal formado o sin cerrar"); }
    "¡" { errorLexico("Comentario de bloque sin cerrar"); }

    // Detectar caracteres no reconocidos
    [^] { errorLexico("Caracter no reconocido"); }
}

// Recuperacion de errores en modo panico
<PANICO> {

    [^\r\n]+ { }

    {SaltoLinea} { yybegin(YYINITIAL); }
}