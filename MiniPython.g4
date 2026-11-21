grammar MiniPython;

//  MiniPython: lightweight Python 3 parser
//  Deliverable 1: arithmetic + assignment operators
//  Deliverable 2: if/elif/else blocks + conditional statements

// ------------- parser rules --------------

// whole input file: statements separated by line breaks
script
    : LINE_END? (instruction (LINE_END instruction)*)? LINE_END? EOF
    ;

// one top-level statement
instruction
    : assignment
    | decision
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

// if block with optional elif blocks and optional else block
decision
    : ifPart elifPart* elsePart?
    ;

ifPart
    : IF_KW logic COLON body
    ;

elifPart
    : LINE_END ELIF_KW logic COLON body
    ;

elsePart
    : LINE_END ELSE_KW COLON body
    ;

// indented lines under an if, elif, or else
body
    : (BODY_LINE assignment)+
    ;

// boolean logic, listed from highest to lowest precedence
logic
    : NOT_KW logic                       # notLogic
    | logic AND_KW logic                 # andLogic
    | logic OR_KW logic                  # orLogic
    | LPAREN logic RPAREN                # groupLogic
    | calc (compareOp calc)?             # compareLogic
    ;

compareOp
    : LT_OP
    | LE_OP
    | GT_OP
    | GE_OP
    | EQ_OP
    | NE_OP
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

// comparison operators
LE_OP : '<=' ;
GE_OP : '>=' ;
EQ_OP : '==' ;
NE_OP : '!=' ;
LT_OP : '<' ;
GT_OP : '>' ;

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
COLON  : ':' ;

// keywords (must come before NAME)
IF_KW   : 'if' ;
ELIF_KW : 'elif' ;
ELSE_KW : 'else' ;
AND_KW  : 'and' ;
OR_KW   : 'or' ;
NOT_KW  : 'not' ;
TRUE    : 'True' ;
FALSE   : 'False' ;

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

// line break into an indented line (one tab or four spaces)
BODY_LINE : BLANK_LINES EOL STEP ;

// line break into an unindented line
LINE_END : BLANK_LINES EOL ;

fragment EOL         : '\r'? '\n' | '\r' ;
fragment BLANK_LINES : (EOL [ \t]*)* ;
fragment STEP        : '\t' | '    ' ;

// spaces and tabs inside a line are ignored
GAP : [ \t]+ -> skip ;