grammar MiniPython;

//  MiniPython: lightweight Python 3 parser
//  Deliverable 1: arithmetic + assignment operators

// ------------- parser rules --------------

// whole input file: statements separated by line breaks
script
    : LINE_END* (instruction (LINE_END+ instruction)*)? LINE_END* EOF
    ;

// one statement on its own line
instruction
    : assignment
    ;

// variable, assignment operator, value
assignment
    : NAME updateOp calc
    ;

updateOp
    : SET
    | ADD_SET
    | SUB_SET
    | MUL_SET
    | DIV_SET
    ;

// arithmetic, listed from highest to lowest precedence
calc
    : sign=(ADD_OP | SUB_OP) calc                 # signedCalc
    | calc op=(MUL_OP | DIV_OP | MOD_OP) calc     # scaleCalc
    | calc op=(ADD_OP | SUB_OP) calc              # shiftCalc
    | value                                       # valueCalc
    ;

value
    : LPAREN calc RPAREN       # groupValue
    | LBRACK items? RBRACK     # listValue
    | NAME                     # nameValue
    | (INT | FLOAT)            # numberValue
    | STRING                   # textValue
    | (TRUE | FALSE)           # boolValue
    ;

// comma-separated list elements
items
    : calc (COMMA calc)*
    ;

// --------------- lexer rules --------------

// assignment operators
ADD_SET : '+=' ;
SUB_SET : '-=' ;
MUL_SET : '*=' ;
DIV_SET : '/=' ;
SET     : '=' ;

// arithmetic operators
ADD_OP : '+' ;
SUB_OP : '-' ;
MUL_OP : '*' ;
DIV_OP : '/' ;
MOD_OP : '%' ;

// punctuation
LPAREN : '(' ;
RPAREN : ')' ;
LBRACK : '[' ;
RBRACK : ']' ;
COMMA  : ',' ;

// boolean constants (must come before NAME)
TRUE  : 'True' ;
FALSE : 'False' ;

// identifiers
NAME : [a-zA-Z_] [a-zA-Z_0-9]* ;

// numbers
FLOAT : DIGITS '.' DIGITS ;
INT   : DIGITS ;
fragment DIGITS : [0-9]+ ;

// single- or double-quoted strings
STRING
    : '"' (~["\\\r\n] | '\\' .)* '"'
    | '\'' (~['\\\r\n] | '\\' .)* '\''
    ;

// line breaks end statements
LINE_END : '\r'? '\n' | '\r' ;

// spaces and tabs are ignored
GAP : [ \t]+ -> skip ;