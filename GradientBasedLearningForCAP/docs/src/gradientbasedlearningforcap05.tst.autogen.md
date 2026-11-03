
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/Expressions.g

julia> e1 = Expression( ["x", "y"], "x + Sin( y )" )
x + Sin( y )

julia> e2 = Expression( ["y", "z"], "( y + Sin( z ) ) ^ 2" )
(y + Sin( z )) ^ 2

julia> CategoriesOfObject( e1 )
[ "IsExtAElement", "IsNearAdditiveElement", "IsNearAdditiveElementWithZero",
  "IsNearAdditiveElementWithInverse", "IsAdditiveElement", "IsExtLElement",
  "IsExtRElement", "IsMultiplicativeElement", "IsExpression" ]

julia> KnownAttributesOfObject( e1 )
[ "StringGAP", "Variables" ]

julia> StringGAP( e1 )
"x + Sin( y )"

julia> Variables( e1 )
[ "x", "y" ]

julia> Variables( e2 )
[ "y", "z" ]

julia> e1 + e2
x + Sin( y ) + (y + Sin( z )) ^ 2

julia> e1 * e2
(x + Sin( y )) * (y + Sin( z )) ^ 2

julia> e = Sin( e1 ) / e2
Sin( x + Sin( y ) ) / (y + Sin( z )) ^ 2

julia> Variables( e )
[ "x", "y", "z" ]

julia> ConstantExpression( "tau" )
tau

julia> Variables( tau )
[  ]

julia> e3 = e1 * Sin( tau )
(x + Sin( y )) * Sin( tau )

julia> Variables( e3 )
[ "x", "y" ]

julia> f = AsFunction( e )
function( vec ) ... end

julia> Display( f )
function ( vec )
    local x, y, z
    @Assert( 0, IsDenseList( vec ) and Length( vec ) == 3 )
    x = vec[1]
    y = vec[2]
    z = vec[3]
    return Sin( x + Sin( y ) ) / (y + Sin( z )) ^ 2
end

julia> x = [ 3, 2, 4 ]
[ 3, 2, 4 ]

julia> f( x )
-0.449348

julia> dummy_input = CreateContextualVariables( [ "x1", "x2", "x3" ] )
[ x1, x2, x3 ]

julia> f( dummy_input )
Sin( x1 + Sin( x2 ) ) / (x2 + Sin( x3 )) ^ 2

julia> AssignExpressions( dummy_input )

julia> x1
x1

julia> Variables( x1 )
[ "x1", "x2", "x3" ]

julia> [ [ x1, x2 ] ] * [ [ x3 ], [ -x3 ] ]
[ [ x1 * x3 + x2 * (- x3) ] ]

```
