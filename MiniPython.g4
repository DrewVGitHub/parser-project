grammar MiniPython;

//  MiniPython: lightweight Python 3 parser
//  Deliverable 1: arithmetic + assignment operators
//  Deliverable 2: if/elif/else blocks + conditional statements
//  Deliverable 3: while/for loops + nested structures + comments

// ------------ parser rules --------------

// whole input file: unindented statements separated by line breaks
script
    : LINE_END* (line0 (LINE_END+ line0)*)? LINE_END* EOF
    ;

// *** indentation level 0 (no indent) ***

line0
    : assignment
    | branch0
    | loop0
    ;

branch0
    : ifHead body1 (LINE_END elifHead body1)* (LINE_END elseHead body1)?
    ;

loop0
    : (whileHead | forHead) body1
    ;

// *** indentation level 1 ***

body1
    : (LINE_D1 line1)+
    ;

line1
    : assignment
    | branch1
    | loop1
    ;

branch1
    : ifHead body2 (LINE_D1 elifHead body2)* (LINE_D1 elseHead body2)?
    ;

loop1
    : (whileHead | forHead) body2
    ;

// *** indentation level 2 ***

body2
    : (LINE_D2 line2)+
    ;

line2
    : assignment
    | branch2
    | loop2
    ;

branch2
    : ifHead body3 (LINE_D2 elifHead body3)* (LINE_D2 elseHead body3)?
    ;

loop2
    : (whileHead | forHead) body3
    ;

// *** indentation level 3 ***

body3
    : (LINE_D3 line3)+
    ;

line3
    : assignment
    | branch3
    | loop3
    ;

branch3
    : ifHead body4 (LINE_D3 elifHead body4)* (LINE_D3 elseHead body4)?
    ;

loop3
    : (whileHead | forHead) body4
    ;

// *** indentation level 4 (deepest level) ***

body4
    : (LINE_D4 assignment)+
    ;

// *** block headers ***

ifHead
    : IF_KW logic COLON
    ;

elifHead
    : ELIF_KW logic COLON
    ;

elseHead
    : ELSE_KW COLON
    ;

whileHead
    : WHILE_KW logic COLON
    ;

forHead
    : FOR_KW NAME IN_KW calc COLON
    ;

// *** statements and expressions ***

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
    : LPAREN calc RPAREN            # groupValue
    | LBRACK items? RBRACK          # listValue
    | NAME LPAREN items? RPAREN     # callValue
    | NAME                          # nameValue
    | (INT | FLOAT)                 # numberValue
    | STRING                        # textValue
    | (TRUE | FALSE)                # boolValue
    ;

// comma-separated list elements or call arguments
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
IF_KW    : 'if' ;
ELIF_KW  : 'elif' ;
ELSE_KW  : 'else' ;
FOR_KW   : 'for' ;
IN_KW    : 'in' ;
WHILE_KW : 'while' ;
AND_KW   : 'and' ;
OR_KW    : 'or' ;
NOT_KW   : 'not' ;
TRUE     : 'True' ;
FALSE    : 'False' ;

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

// line breaks, named by the indentation of the next line
// (one level = one tab or four spaces)
LINE_D4  : FILLER EOL STEP STEP STEP STEP ;
LINE_D3  : FILLER EOL STEP STEP STEP ;
LINE_D2  : FILLER EOL STEP STEP ;
LINE_D1  : FILLER EOL STEP ;
LINE_END : FILLER EOL ;

fragment EOL    : '\r'? '\n' | '\r' ;
fragment STEP   : '\t' | '    ' ;

// blank lines and comment-only lines between statements
fragment FILLER : (EOL [ \t]* (REMARK_TEXT [ \t]*)?)* ;

// # comments and ''' / """ comment blocks
fragment REMARK_TEXT
    : '#' ~[\r\n]*
    | '\'\'\'' (~'\'' | '\'' ~'\'' | '\'\'' ~'\'')* '\'\'\''
    | '"""' (~'"' | '"' ~'"' | '""' ~'"')* '"""'
    ;

// comments not caught by a line break (end of a code line, start or end of file)
REMARK : REMARK_TEXT -> skip ;

// spaces and tabs inside a line are ignored
GAP : [ \t]+ -> skip ;