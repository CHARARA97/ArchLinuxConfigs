; extends
; ---------------------------------------------------------------------------------------------------
; 修正 cpp 查询里「大写开头 = 构造函数」的启发式
; ---------------------------------------------------------------------------------------------------
; nvim-treesitter 的 cpp 查询会把「大写开头的函数调用」也标成 @constructor，
; 于是函数调用和函数定义同色（tokyonight 下都会变紫）。
; 这里在 after 查询里把调用处重新捕获为 @function.call / @function.method.call：
; after 查询最后加载，同一位置、同优先级下后设置的高亮覆盖 @constructor，
; 结果是「定义 = @constructor（紫），调用 = @function.call（白）」。
; ---------------------------------------------------------------------------------------------------

(call_expression
  function: (identifier) @function.call)

(call_expression
  function: (qualified_identifier
    name: (identifier) @function.call))

(call_expression
  function: (field_expression
    field: (field_identifier) @function.method.call))

; ---------------------------------------------------------------------------------------------------
; 运算符细分
; ---------------------------------------------------------------------------------------------------
; 把原本统一落在 @operator 的符号按语义拆开，便于在主题里分别配色。
; 只拆原本就是 @operator 的；. :: ? : 原本属于 @punctuation / @keyword，不动它们，
; 因此细分组的默认颜色与 @operator 相同时观感完全不变。
; ---------------------------------------------------------------------------------------------------

; 算术
(binary_expression
  operator: ["+" "-" "*" "/" "%"] @operator.arithmetic)

; 比较
(binary_expression
  operator: ["==" "!=" "<" ">" "<=" ">=" "<=>"] @operator.comparison)

; 逻辑
(binary_expression
  operator: ["&&" "||"] @operator.logical)

; 位运算
(binary_expression
  operator: ["&" "|" "^" "<<" ">>"] @operator.bitwise)

; 赋值（含 = += -= *= /= %= &= |= ^= <<= >>=）
(assignment_expression
  operator: _ @operator.assignment)

; 声明里的初始化：int a = 1;      （语法上是 init_declarator，不是 assignment_expression）
(init_declarator
  "=" @operator.assignment)

; 默认参数：void f(int a = 1)
(optional_parameter_declaration
  "=" @operator.assignment)

; 自增自减：++ --（前置与后置都走 update_expression）
(update_expression
  operator: _ @operator.update)

; 一元：! ~ - + 以及解引用 * / 取地址 &
(unary_expression
  operator: _ @operator.unary)

(pointer_expression
  operator: ["*" "&"] @operator.unary)

; 成员访问箭头 ->
(field_expression
  operator: "->" @operator.member)

; ---------------------------------------------------------------------------------------------------
; 关键字运算符与标点类运算符
; ---------------------------------------------------------------------------------------------------
; 这些原本分属 @keyword.operator / @keyword.conditional.ternary / @punctuation.*，
; 这里按最具体的 AST 节点重新捕获，便于单独配色；默认颜色在主题里沿用它们原来的值。
; ---------------------------------------------------------------------------------------------------

; sizeof / alignof
(sizeof_expression  "sizeof"  @operator.sizeof)
(alignof_expression "alignof" @operator.sizeof)

; new / delete（delete[] 的 [] 也归这里）
(new_expression    "new"    @operator.alloc)
(delete_expression "delete" @operator.alloc)

; 三元 ? :
(conditional_expression "?" @operator.ternary)
(conditional_expression ":" @operator.ternary)

; 作用域解析 ::
(qualified_identifier "::" @operator.scope)

; 成员访问 .
(field_expression "." @operator.dot)

; 构造函数的成员初始化列表：S() : v(0) {}
(field_initializer_list ":" @operator.init)

; 析构函数 ~
(destructor_name "~" @operator.destructor)

; 下标 []（[] 包在 subscript_argument_list 里，不是 subscript_expression 的直接子节点）
(subscript_argument_list "[" @operator.subscript)
(subscript_argument_list "]" @operator.subscript)


; ---------------------------------------------------------------------------------------------------
; 声明符里的 * 和 &（属于类型声明，不是运算符）
; ---------------------------------------------------------------------------------------------------
; int *p / const char *s / int **pp / int &r 这些 * & 落在 pointer_declarator / reference_declarator 里，
; 原本被粗捕获为 @operator，与真正的解引用/取地址同色。这里单独分出来，方便配成类型色或弱化色。
; 注意：parenthesized_declarator 下没有直接子节点 *，函数指针 int (*fp)() 的 * 走 pointer_declarator。
(pointer_declarator   "*" @operator.declarator)
(reference_declarator "&" @operator.declarator)
