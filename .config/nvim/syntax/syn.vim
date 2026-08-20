" Synergy syntax highlighting — bootstrap regex layer.
" Semantic tokens arrive later via the Synergy LSP.

if exists("b:current_syntax")
  finish
endif

" Keywords
syntax keyword synKeyword if else loop brk cont defer fnc ret impl syn asm as
syntax keyword synBoolean true false

highlight default link synKeyword Keyword
highlight default link synBoolean Boolean

" Builtin types and structural values
syntax keyword synBuiltinType i8 i16 i32 i64 i128 u8 u16 u32 u64 u128 usize isize
syntax keyword synBuiltinType f32 f64 f128 bln str chr utf8 utf8c utf16 utf16c type
syntax keyword synBuiltinValue Some None Ready Pending Continue Break Ok Err

highlight default link synBuiltinType Type
highlight default link synBuiltinValue Constant

" Functions
syntax match synFuncDef /\<fnc\s\+\K\k*/ contains=synKeyword
syntax match synFuncCall /\<\K\k*(\@=/

highlight default link synFuncDef Function
highlight default link synFuncCall Function

" Types, labels, namespace paths
syntax match synTypeDecl /\<\K\k*\s*:\s*type\>/ contains=synBuiltinType
syntax match synLabel /'\K\k*/
syntax match synNamespace /\<\K\k*\.\K\k*/

highlight default link synTypeDecl Type
highlight default link synLabel Label
highlight default link synNamespace Include

" Comments
syntax match synComment "\/\/.*$"
syntax region synComment start="/\*" end="\*/" fold
syntax match synDocComment "\/\/\/.*$"

highlight default link synComment Comment
highlight default link synDocComment SpecialComment

" Strings and characters
syntax region synString start=/"/ skip=/\\"/ end=/"/ oneline
syntax region synRawString start=/r"/ end=/"/ oneline
syntax region synRawString start=/r'/ end=/'/ oneline
syntax region synChar start=/'/ skip=/\\'/ end=/'/ oneline

highlight default link synString String
highlight default link synRawString String
highlight default link synChar Character

" Numbers
syntax match synNumber "\<0[xX][0-9a-fA-F]\+\>"
syntax match synNumber "\<0[bB][01]\+\>"
syntax match synNumber "\<0[oO][0-7]\+\>"
syntax match synNumber "\<\d\+\>"
syntax match synFloat "\<\d\+\.\d\+\([eE][+-]\?\d\+\)\?\>"
syntax match synFloat "\<\d\+[eE][+-]\?\d\+\>"

highlight default link synNumber Number
highlight default link synFloat Float

" Operators
syntax match synOperator "[+\-*/%&|^<>=!~?@]"
syntax match synArrow "->\|~>\|-@>\|~@>"
syntax match synBindingOp ":=\|~:=\|#=\|~#=\|=\|~=\|:"
syntax match synRange "\.\.=\?\|=\\.\\."

highlight default link synOperator Operator
highlight default link synArrow Operator
highlight default link synBindingOp Operator
highlight default link synRange Constant

" Mangling artifacts and privacy markers
syntax match synMangled "\$\K\k*"
highlight default link synMangled Special

" Delimiters
syntax match synDelimiter "[{}\[\]()]"
highlight default link synDelimiter Delimiter

let b:current_syntax = "syn"
