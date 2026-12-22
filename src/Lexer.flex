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

    // Genera un token conservando el lexema y su ubicacion.
    private Symbol token(int tipo) {
        return new Symbol(
            tipo,
            yyline + 1,
            yycolumn + 1,
            yytext()
        );
    }

    // Reporta el error y activa el modo panico.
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

    // Retorna la cantidad de errores detectados.
    public int getCantidadErrores() {
        return cantidadErrores;
    }

%}

// Definiciones regulares
SaltoLinea = \r\n|\r|\n
Espacio = [ \t\f]+

%%

<YYINITIAL> {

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

    // Ignorar espacios y saltos de linea
    {Espacio}|{SaltoLinea} { }

    // Detectar caracteres no reconocidos
    [^] { errorLexico("Caracter no reconocido"); }
}

// Recuperacion de errores en modo panico
<PANICO> {

    [^\r\n]+ { }

    {SaltoLinea} { yybegin(YYINITIAL); }
}