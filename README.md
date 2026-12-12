# MiniPython Parser

An ANTLR 4 parser for a subset of Python 3, built for CMP_SC 4450. The grammar (`MiniPython.g4`) parses Python code and outputs a parse tree.

**Supported:** arithmetic and assignment operators, if/elif/else, comparison and logical operators (`and`, `or`, `not`), while/for loops, nested structures (up to 4 levels), and `#` / `'''` comments.

## Team

- Drew Vercelli

## Requirements

- Windows (PowerShell)
- Python 3.12
- Java 11+ (installed automatically by `antlr4-tools` if missing)
- ANTLR 4.13.2
- `antlr4-python3-runtime` 4.13.2

## Setup

```
git clone https://github.com/DrewVGitHub/parser-project.git
cd parser-project
pip install antlr4-tools antlr4-python3-runtime==4.13.2
```

## How to Run

Generate the Python parser:

```
antlr4 -v 4.13.2 -Dlanguage=Python3 -o generated MiniPython.g4
```

Run it on a test file:

```
python main.py tests/project_deliverable_3.py
```

This prints the parse tree and `Syntax errors: 0` if the file parsed successfully.

To view the parse tree as an image:

```
antlr4-parse MiniPython.g4 script -gui tests/project_deliverable_3.py
```

## Demo Video

The demo video is submitted on Canvas with the project.