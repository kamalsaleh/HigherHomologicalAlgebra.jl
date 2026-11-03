
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/OneEpochUpdateLens.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> Para = CategoryOfParametrisedMorphisms( Smooth )
CategoryOfParametrisedMorphisms( SkeletalSmoothMaps )

julia> Lenses = CategoryOfLenses( Smooth )
CategoryOfLenses( SkeletalSmoothMaps )

julia> f = Smooth.Power( 3 ) - Smooth.Power( 2 ) - Smooth.Constant([ 4 ])
ℝ^1 -> ℝ^1

julia> Display( f )
ℝ^1 -> ℝ^1
‣ x1 ^ 3 + (- x1 ^ 2) + - 4

julia> f = PreCompose( f, Smooth.Power( 2 ) )
ℝ^1 -> ℝ^1

julia> Display( f )
ℝ^1 -> ℝ^1

‣ (x1 ^ 3 + (- x1 ^ 2) + - 4) ^ 2

julia> f = MorphismConstructor( Para, Para.0, [ Smooth.1, f ], Para.1 )
ℝ^0 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^1

Underlying Morphism:
-------------------
ℝ^1 -> ℝ^1

julia> dummy_input = CreateContextualVariables( [ "theta" ] )
[ theta ]

julia> Display( f; dummy_input = dummy_input )
ℝ^0 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^1

Underlying Morphism:
-------------------
ℝ^1 -> ℝ^1

‣ (theta ^ 3 + (- theta ^ 2) + -4) ^ 2

julia> optimizer = Lenses.AdamOptimizer( :learning_rate = 0.01,
                        beta1 = 0.9, beta2 = 0.999, epsilon = 1.e-7 )
function( n ) ... end

julia> dummy_input = CreateContextualVariables( [ "t", "m", "v", "theta", "g" ] )
[ t, m, v, theta, g ]

julia> Display( optimizer( 1 ); dummy_input = dummy_input )
(ℝ^4, ℝ^4) -> (ℝ^1, ℝ^1) defined by:

Get Morphism:
------------
ℝ^4 -> ℝ^1

‣ theta

Put Morphism:
------------
ℝ^5 -> ℝ^4

‣ t + 1
‣ 0.9 * m + 0.1 * g
‣ 0.999 * v + 0.001 * g ^ 2
‣ theta + 0.01 / (1 - 0.999 ^ t) * ((0.9 * m + 0.1 * g) /
(1.e-07 + Sqrt( (0.999 * v + 0.001 * g ^ 2) / (1 - 0.999 ^ t) )))

julia> update_lens = OneEpochUpdateLens( f, optimizer, [ [ ] ], 1 )
(ℝ^4, ℝ^4) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^4 -> ℝ^1

Put Morphism:
------------
ℝ^4 -> ℝ^4

julia> dummy_input = CreateContextualVariables( [ "t", "m", "v", "theta" ] )
[ t, m, v, theta ]

julia> Display( update_lens; dummy_input = dummy_input )
(ℝ^4, ℝ^4) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^4 -> ℝ^1

‣ (theta ^ 3 + (- theta ^ 2) + -4) ^ 2 / 1 / 1

Put Morphism:
------------
ℝ^4 -> ℝ^4

‣ t + 1
‣ 0.9 * m + 0.1 * (-1 * (1 * (2 * (theta ^ 3 + (- theta ^ 2) + -4) ^ 1 *
  (3 * theta ^ 2 + (- 2 * theta ^ 1)) * 1) * 1 * 1))
‣ 0.999 * v + 0.001 * (-1 * (1 * (2 * (theta ^ 3 + (- theta ^ 2) + -4) ^ 1 *
  (3 * theta ^ 2 + (- 2 * theta ^ 1)) * 1) * 1 * 1)) ^ 2
‣ theta + 0.01 / (1 - 0.999 ^ t) * ((0.9 * m + 0.1 *
  (-1 * (1 * (2 * (theta ^ 3 + (- theta ^ 2) + -4) ^ 1 * 
  (3 * theta ^ 2 + (- 2 * theta ^ 1)) * 1) * 1 * 1))) /
  (1.e-07 + Sqrt( (0.999 * v + 0.001 * (-1 * (1 * (2 *
  (theta ^ 3 + (- theta ^ 2) + -4) ^ 1 * (3 * theta ^ 2 + (- 2 * theta ^ 1)) * 1)
  * 1 * 1)) ^ 2) / (1 - 0.999 ^ t) )))

julia> Fit( update_lens, 10000, [ 1, 0, 0, 8 ]; verbose = false )
[ 10001, 4.11498e-13, 1463.45, 2. ]

julia> UnderlyingMorphism( f )( [ 2. ] )
[ 0. ]

```
