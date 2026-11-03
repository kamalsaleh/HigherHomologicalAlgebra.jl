
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/CategoryOfSkeletalSmoothMaps.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> dummy_input = CreateContextualVariables( [ "x1", "x2" ] )
[ x1, x2 ]

julia> g1 = MorphismConstructor( Smooth,
                Smooth.2,
                PairGAP(
                  x -> [ 3 * x[1], Exp( x[2] ), x[1] ^ 3 + Log( x[2] ) ],
                  x -> [ [ 3, 0 ],
                         [ 0, Exp( x[2] ) ],
                         [ 3 * x[1] ^ 2, 1 / x[2] ] ] ),
                Smooth.3 )
ℝ^2 -> ℝ^3

julia> Display( g1 )
ℝ^2 -> ℝ^3
‣ 3 * x1
‣ Exp( x2 )
‣ x1 ^ 3 + Log( x2 )

julia> Map( g1 )( dummy_input )
[ 3 * x1, Exp( x2 ), x1 ^ 3 + Log( x2 ) ]

julia> JacobianMatrix( g1 )( dummy_input )
[ [ 3, 0 ], [ 0, Exp( x2 ) ], [ 3 * x1 ^ 2, 1 / x2 ] ]

julia> "# Use python to compute the Jacobian Matrix";

julia> g2 = SmoothMap( Smooth,
                Smooth.2,
                x -> [ 3 * x[1], Exp( x[2] ), x[1] ^ 3 + Log( x[2] ) ],
                Smooth.3,
                true
              )
ℝ^2 -> ℝ^3

julia> g1 == g2
true

julia> "# Use python to compute the Jacobian Matrix";

julia> g3 = SmoothMap( Smooth,
                Smooth.2,
                [ "3 * x1", "Exp( x2 )", "x1 ^ 3 + Log( x2 )" ],
                Smooth.3,
                true
              )
ℝ^2 -> ℝ^3

julia> g3 == g1
true

julia> "# Lazy evaluation of the Jacobian Matrix";

julia> g4 = SmoothMap( Smooth,
                Smooth.2,
                [ "3 * x1", "Exp( x2 )", "x1 ^ 3 + Log( x2 )" ],
                Smooth.3,
                false
              )
ℝ^2 -> ℝ^3

julia> g4 == g1
true

julia> Map( g4 )( dummy_input )
[ 3 * x1, Exp( x2 ), x1 ^ 3 + Log( x2 ) ]

julia> J = JacobianMatrix( g4 )( [ 1, 2 ] )
[ [ Diff( [ "x1", "x2" ], "3 * x1", 1 )( [ 1, 2 ] ),
      Diff( [ "x1", "x2" ], "3 * x1", 2 )( [ 1, 2 ] ) ], 
  [ Diff( [ "x1", "x2" ], "Exp( x2 )", 1 )( [ 1, 2 ] ),
      Diff( [ "x1", "x2" ], "Exp( x2 )", 2 )( [ 1, 2 ] ) ], 
  [ Diff( [ "x1", "x2" ], "x1 ^ 3 + Log( x2 )", 1 )( [ 1, 2 ] ), 
      Diff( [ "x1", "x2" ], "x1 ^ 3 + Log( x2 )", 2 )( [ 1, 2 ] ) ] ]

julia> "# Evaluation uses python to compute the derivatives";

julia> Eval( J[3][2] )
1/2

julia> Diff( [ "x1", "x2" ], "x1 ^ 3 + Log( x2 )", 2 )( [ 1, 2 ] )
1/2

julia> Eval( J )
[ [ 3, 0 ], [ 0, 7.38906 ], [ 3, 1/2 ] ]

```
