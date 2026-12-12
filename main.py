import sys
from antlr4 import FileStream, CommonTokenStream
sys.path.insert(0, "generated")
from MiniPythonLexer import MiniPythonLexer
from MiniPythonParser import MiniPythonParser

# read the input file
source = FileStream(sys.argv[1], encoding="utf-8")

# split the input into tokens
lexer = MiniPythonLexer(source)
tokens = CommonTokenStream(lexer)

# parse tokens starting from the script rule
parser = MiniPythonParser(tokens)
tree = parser.script()

# print the parse tree and error count
print(tree.toStringTree(recog=parser))
print("Syntax errors:", parser.getNumberOfSyntaxErrors())