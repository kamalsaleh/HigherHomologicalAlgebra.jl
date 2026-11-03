
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/Expressions.g

julia> dummy_input = CreateContextualVariables( [ "a", "b", "c" ] )
[ a, b, c ]

julia> AssignExpressions( dummy_input );

julia> e = Sin( a ) + Cos( b )
Sin( a ) + Cos( b )

julia> Diff( e, 1 )( dummy_input )
Cos( a )

julia> LazyDiff( e, 1 )( dummy_input )
Diff( [ "a", "b", "c" ], "(Sin(a))+(Cos(b))", 1 )( [ a, b, c ] )

julia> JacobianMatrixUsingPython( [ a*Cos(b)+Exp(c), a*b*c ], [ 1, 2, 3 ] )
[ [ "Cos(b)", "-a*Sin(b)", "Exp(c)" ], [ "b*c", "a*c", "a*b" ] ]

julia> JacobianMatrix(
          [ "a", "b", "c" ],
          [ "a*Cos(b)+Exp(c)", "a*b*c" ],
          [ 1, 2, 3 ] )(dummy_input)
[ [ Cos(b), (-a)*Sin(b), Exp(c) ], [ b*c, a*c, a*b ] ]

julia> SimplifyExpressionUsingPython(
          [ "a", "b" ],
          [ "Sin(a)^2 + Cos(a)^2", "Exp(Log(b))" ] )
[ "1", "b" ]

julia> LaTeXOutputUsingPython( e )
"\\sin[\\left(a \\right)] + \\cos[\\left(b \\right)]"

julia> AsCythonFunction( [[ "x", "y" ], [ "z" ]], ["f", "g"], ["x*y", "Sin(z)"] );

julia> """
        It will produce output similar to the following lines:
        $ cd /tmp/gaptempdirI6rq3l/
        $ python
        >>> from cython_functions import f, g
        >>> w == [ 2, 3 ] # || any other vector in R^2
        >>> f(w)
        6.0
        """;

```
